function Get-PortableUpdateTemplate {
  $repository = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
  $source = Get-Content (Join-Path $repository 'lib/common/windows_portable_update.dart') -Raw
  $template = [regex]::Match($source, "(?s)const _scriptTemplate = r'''\r?\n(.*?)''';").Groups[1].Value
  $shellIcons = [regex]::Match($source, "(?s)const _refreshShellIconsFunction = r'''\r?\n(.*?)''';").Groups[1].Value
  if (-not $template -or -not $shellIcons) { throw 'Portable updater template not found' }
  $template.Replace('__REFRESH_SHELL_ICONS__', $shellIcons).Replace("`r`n", "`n")
}
