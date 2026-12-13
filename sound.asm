; -----------------------------------------------------------
; sound.asm - single-voice SFX driver: each effect is a
; waveform + start pitch + per-frame pitch slide + duration,
; played on SID voice 1 (sustain 0, the decay shapes it)
; -----------------------------------------------------------

!source "lib/acmelib/core/c64/sfx1.asm"

; ---- effect tables:
; cursor, select, rotate, deny, win, lose, step, wind ----
sfxfreq:  !byte $50, $20, $0c, $06, $20, $38, $40, $28
sfxslide: !byte $00, $04, $00, $00, $02, $ff, $00, $00
sfxctrl:  !byte $11, $21, $81, $21, $11, $21, $11, $11
sfxad:    !byte $06, $08, $06, $08, $0a, $0a, $03, $03
sfxdur:   !byte $04, $0a, $05, $0c, $28, $30, $02, $02

!source "lib/acmelib/core/c64/sfx1_vars.asm"
