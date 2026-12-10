; Ganchos do instalador (NSIS) do CLEAN.
; O app antes se chamava FluxTweakers. Como o nome do produto mudou, o Windows
; trata o CLEAN como um programa novo. Aqui a gente remove, sem mostrar nada,
; a instalação antiga e os atalhos antigos, pra não ficar dois apps no PC.
; Os dados do usuário (contas, perfis, ajustes salvos) ficam intactos: eles
; moram numa pasta ligada ao identificador do app, que não mudou.

!macro NSIS_HOOK_PREINSTALL
  ; (sem rótulos: saltos relativos, pra a macro poder ser usada mais de uma vez)
  ReadRegStr $R0 HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\FluxTweakers" "UninstallString"
  StrCmp $R0 "" 0 +3
  ReadRegStr $R0 HKLM "Software\Microsoft\Windows\CurrentVersion\Uninstall\FluxTweakers" "UninstallString"
  StrCmp $R0 "" +3 0
  ExecWait '$R0 /S' $R1
  Sleep 2500
  Delete "$DESKTOP\FluxTweakers.lnk"
  Delete "$SMPROGRAMS\FluxTweakers.lnk"
!macroend

!macro NSIS_HOOK_POSTINSTALL
!macroend

!macro NSIS_HOOK_PREUNINSTALL
  ; remove a tarefa de início automático (o app abre como administrador por ela)
  nsExec::Exec 'schtasks /Delete /TN "CLEAN" /F'
  Pop $R9
!macroend

!macro NSIS_HOOK_POSTUNINSTALL
!macroend
