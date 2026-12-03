package main

import (
	"context"
	"net/http"
	"net/http/httptest"
	"sync/atomic"
	"testing"

	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/adapter/outboundgroup"
	"github.com/metacubex/mihomo/adapter/provider"
	"github.com/metacubex/mihomo/common/utils"
	"github.com/metacubex/mihomo/constant"
	P "github.com/metacubex/mihomo/constant/provider"
	"github.com/metacubex/mihomo/tunnel"
)

func TestManualDelayUsesGroupPolicyWithoutUpdatingHealth(t *testing.T) {
	var status atomic.Int32
	fixture := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		if got := status.Load(); got != 0 {
			w.WriteHeader(int(got))
			return
		}
		<-r.Context().Done()
	}))
	defer fixture.Close()

	node := namedProxy("node")
	otherNodeWithSameName := namedProxy("node")
	providers := map[string]P.ProxyProvider{}
	proxies := map[string]constant.Proxy{"node": otherNodeWithSameName}
	for name, expected := range map[string]string{"auto": "204", "range": "200-299/302"} {
		group, err := outboundgroup.ParseProxyGroup(
			map[string]any{
				"name": name, "type": "url-test", "url": fixture.URL,
				"expected-status": expected, "proxies": []string{"node"}, "timeout": 150, "empty-fallback": "node",
			},
			map[string]constant.Proxy{"node": node}, providers, nil, nil,
		)
		if err != nil {
			t.Fatal(err)
		}
		proxies[name] = adapter.NewProxy(group)
	}
	tunnel.UpdateProxies(proxies, providers)
	t.Cleanup(func() { tunnel.UpdateProxies(nil, nil) })

	var events []uint16
	oldHook := adapter.UrlTestHook
	adapter.UrlTestHook = func(_ string, _ string, delay uint16, _ bool) { events = append(events, delay) }
	defer func() { adapter.UrlTestHook = oldHook }()
	status.Store(503)
	expected, _ := utils.NewUnsignedRanges[uint16]("204")
	if _, err := node.URLTest(context.Background(), fixture.URL, expected); err != nil {
		t.Fatal(err)
	}
	if node.AliveForTestUrl(fixture.URL) || len(events) != 1 || events[0] != 0 {
		t.Fatalf("unhealthy status wrongly reported as available: events=%v", events)
	}

	for _, tc := range []struct {
		code    int
		group   string
		failure string
	}{
		{204, "auto", ""},
		{503, "auto", "http_status"},
		{302, "auto", "http_status"},
		{302, "range", ""},
		{503, "", "http_status"},
		{0, "auto", "timeout"},
	} {
		status.Store(int32(tc.code))
		result := handleTestDelay(&TestDelayParams{
			GroupName: tc.group, ProxyName: "node", TestUrl: fixture.URL, Timeout: 1000,
		})
		if result.Failure != tc.failure || result.Status != tc.code || (result.Value > 0) != (tc.failure == "") {
			t.Fatalf("code=%d group=%q: got %+v", tc.code, tc.group, result)
		}
	}
	if node.AliveForTestUrl(fixture.URL) || len(events) != 1 {
		t.Fatalf("manual probe wrote automatic health state, events=%v", events)
	}
}

func TestManualDelayUsesProvidersEffectivePolicy(t *testing.T) {
	fixture := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		w.WriteHeader(http.StatusAccepted)
	}))
	defer fixture.Close()

	pd, err := provider.ParseProxyProvider("subscription", map[string]any{
		"type":    "inline",
		"payload": []map[string]any{{"name": "sub-node", "type": "direct"}},
		"health-check": map[string]any{
			"enable": true, "url": fixture.URL, "expected-status": "202", "timeout": 250,
		},
	}, tunnel.Tunnel)
	if err != nil {
		t.Fatal(err)
	}
	providers := map[string]P.ProxyProvider{"subscription": pd}
	proxies := map[string]constant.Proxy{"DIRECT": namedProxy("DIRECT")}
	group, err := outboundgroup.ParseProxyGroup(map[string]any{
		"name": "auto", "type": "url-test", "url": fixture.URL, "expected-status": "204",
		"use": []string{"subscription"}, "empty-fallback": "DIRECT",
	}, proxies, providers, nil, nil)
	if err != nil {
		t.Fatal(err)
	}
	proxies["auto"] = adapter.NewProxy(group)
	tunnel.UpdateProxies(proxies, providers)
	t.Cleanup(func() { tunnel.UpdateProxies(nil, nil) })

	result := handleTestDelay(&TestDelayParams{
		GroupName: "auto", ProxyName: "sub-node", TestUrl: fixture.URL, Timeout: 1000,
	})
	if result.Value <= 0 || result.Status != 202 || result.ExpectedStatus != "202" {
		t.Fatalf("same-URL provider policy was ignored: %+v", result)
	}
	_, _, _, timeout := manualDelayTarget(&TestDelayParams{
		GroupName: "auto", ProxyName: "sub-node", Timeout: 1000,
	}, fixture.URL)
	if timeout.Milliseconds() != 250 {
		t.Fatalf("got provider timeout %v, want 250 ms", timeout)
	}
}
