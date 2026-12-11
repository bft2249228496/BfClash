//go:build with_gvisor && !no_tailscale

package main

import (
	"context"
	"errors"
	"net"
	"net/netip"
	"strings"
	"sync"
	"syscall"
	"time"
)

type tailnetDialFunc func(context.Context, string, string) (net.Conn, error)

const tailnetIPv6RetryDelay = time.Minute

// Tailscale races TCP connections, but a connection can win the race and
// subsequently lose its Android network route before registration completes.
// Temporarily reject that address on the next dial so Tailscale can use IPv4.
type tailnetAndroidTransport struct {
	dial tailnetDialFunc
	now  func() time.Time

	mu       sync.Mutex
	resolved map[string][]netip.Addr
	retryAt  map[netip.Addr]time.Time
}

func (t *tailnetAndroidTransport) observeLookup(host string, ips []netip.Addr) {
	host = strings.TrimSuffix(strings.ToLower(host), ".")
	if host != "controlplane.tailscale.com" && host != "login.tailscale.com" {
		return
	}

	var ipv6 []netip.Addr
	var hasIPv4 bool
	for _, ip := range ips {
		ip = ip.Unmap()
		if ip.Is4() {
			hasIPv4 = true
		} else if ip.Is6() {
			ipv6 = append(ipv6, ip)
		}
	}
	t.mu.Lock()
	defer t.mu.Unlock()
	if !hasIPv4 {
		delete(t.resolved, host)
		return
	}
	t.resolved[host] = ipv6
}

func (t *tailnetAndroidTransport) dialContext(ctx context.Context, network, address string) (net.Conn, error) {
	endpoint, err := netip.ParseAddrPort(address)
	if err != nil || network != "tcp" || !endpoint.Addr().Is6() || endpoint.Addr().Is4In6() {
		return t.dial(ctx, network, address)
	}
	ip := endpoint.Addr()
	t.mu.Lock()
	var eligible bool
	for _, ips := range t.resolved {
		for _, resolved := range ips {
			eligible = eligible || resolved == ip
		}
	}
	now := t.now()
	for addr, until := range t.retryAt {
		if !now.Before(until) {
			delete(t.retryAt, addr)
		}
	}
	blocked := eligible && now.Before(t.retryAt[ip])
	t.mu.Unlock()
	if blocked {
		return nil, &net.OpError{Op: "dial", Net: network, Addr: net.TCPAddrFromAddrPort(endpoint), Err: syscall.ENETUNREACH}
	}
	conn, err := t.dial(ctx, network, address)
	if err != nil || !eligible {
		return conn, err
	}
	return &tailnetRouteConn{Conn: conn, onError: func(err error) {
		if errors.Is(err, syscall.ENETUNREACH) || errors.Is(err, syscall.EHOSTUNREACH) {
			t.mu.Lock()
			t.retryAt[ip] = t.now().Add(tailnetIPv6RetryDelay)
			t.mu.Unlock()
		}
	}}, nil
}

type tailnetRouteConn struct {
	net.Conn
	onError func(error)
}

func (c *tailnetRouteConn) Read(buf []byte) (int, error) {
	n, err := c.Conn.Read(buf)
	c.onError(err)
	return n, err
}

func (c *tailnetRouteConn) Write(buf []byte) (int, error) {
	n, err := c.Conn.Write(buf)
	c.onError(err)
	return n, err
}
