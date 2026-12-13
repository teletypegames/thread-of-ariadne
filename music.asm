; -----------------------------------------------------------
; music.asm - two-voice music player on SID voices 2 and 3,
; so voice 1 stays free for the SFX driver: voice 2 carries
; the bass and the hand drum, voice 3 the melody - a plucked
; lyre over the front end, the reedy aulos in the game
;
; every tune is written in the dorian mode on d (d e f g a b
; c), the old greek mode; the game dance runs in 7/8, the
; kalamatianos step: slow - quick - quick
;
; a tune is an order list per voice; an order entry is the
; address of a pattern, a pattern is a run of note/length
; pairs closed by MEND, and a zero word closes the order
; list (it wraps back to its start, so a tune loops forever)
;
; lengths count ticks and a tick is `speed` frames, so the
; tempo sits in the tune header: 4 ticks = a quarter note
;
; note byte: octave 1-6 in the high nibble, semitone in the
; low one; MREST silences the voice, MDRUM strikes the drum
; -----------------------------------------------------------

; ---- instruments ----
INS_DRONE = 0            ; soft triangle drone under the title
INS_BASS  = 1            ; plucked pulse bass for the drum grooves
INS_LEAD  = 2            ; narrow pulse: the reedy aulos
INS_HORN  = 3            ; fuller pulse for the escape fanfare
INS_MOAN  = 4            ; wavering triangle for the game over
INS_LYRE  = 5            ; a plucked string that rings out

DRUM_FH = $28            ; the drum's noise pitch
DRUM_AD = $05            ; and its short decay

!source "lib/acmelib/core/c64/tracker.asm"

; ---- instruments: drone, bass, lead, horn, moan, lyre ----
ins_ctrl: !byte $11, $41, $41, $41, $11, $41
ins_ad:   !byte $69, $09, $29, $18, $8a, $0a
ins_sr:   !byte $c9, $00, $c8, $b8, $ca, $00
ins_pw:   !byte $08, $08, $02, $06, $08, $04
ins_vdep: !byte 0, 0, 4, 3, 5, 0   ; vibrato depth (shift), 0 = none
ins_vdel: !byte 0, 0, 8, 10, 20, 0 ; frames before it starts

; ---- the tunes ----
tune_speed:  !byte 8, 5, 6, 12     ; frames per tick
tune_ordalo: !byte <ord_tb, <ord_gb, <ord_wb, <ord_lb
tune_ordahi: !byte >ord_tb, >ord_gb, >ord_wb, >ord_lb
tune_ordblo: !byte <ord_tm, <ord_gm, <ord_wm, <ord_lm
tune_ordbhi: !byte >ord_tm, >ord_gm, >ord_wm, >ord_lm
tune_insa:   !byte INS_DRONE, INS_BASS, INS_BASS, INS_DRONE
tune_insb:   !byte INS_LYRE, INS_LEAD, INS_HORN, INS_MOAN

; ============================================================
; the title song - a lyre over a drone: the palace at night
; ============================================================
ord_tm: !word pat_tm1, pat_tm2, pat_tm3, pat_tm4, 0
ord_tb: !word pat_tb1, pat_tb2, pat_tb3, pat_tb1, 0

pat_tm1:
    !byte O4+NA, 4, O5+ND, 4, O5+NC, 2, O4+NA, 2, O4+NG, 4
    !byte O4+NF, 4, O4+NG, 2, O4+NA, 2, O4+ND, 8
    !byte MEND
pat_tm2:
    !byte O4+ND, 2, O4+NF, 2, O4+NA, 4, O4+NG, 4, O4+NF, 2, O4+NE, 2
    !byte O4+ND, 4, O4+NE, 2, O4+NF, 2, O4+NE, 8
    !byte MEND
pat_tm3:
    !byte O4+NA, 4, O5+NC, 4, O5+ND, 4, O5+NE, 4
    !byte O5+NF, 2, O5+NE, 2, O5+ND, 2, O5+NC, 2, O5+ND, 8
    !byte MEND
pat_tm4:
    !byte O5+NC, 4, O4+NA, 4, O4+NG, 2, O4+NF, 2, O4+NE, 4
    !byte O4+ND, 12, MREST, 4
    !byte MEND

pat_tb1:
    !byte O2+ND, 16, O1+NA, 16, MEND
pat_tb2:
    !byte O2+ND, 16, O2+NC, 16, MEND
pat_tb3:
    !byte O1+NG, 16, O1+NA, 16, MEND

; ============================================================
; the game song - the kalamatianos: 7/8, slow - quick - quick,
; the aulos weaving over bass and drum
; ============================================================
ord_gm: !word pat_gm1, pat_gm2, pat_gm3, pat_gm4, 0
ord_gb: !word pat_gbd, pat_gbd, pat_gbc, pat_gbd
        !word pat_gbd, pat_gba, pat_gbd, pat_gbd, 0

pat_gm1:
    !byte O5+ND, 6, O5+NC, 4, O4+NA, 4
    !byte O4+NG, 6, O4+NA, 4, O4+NF, 4
    !byte MEND
pat_gm2:
    !byte O4+NA, 2, O5+NC, 2, O5+ND, 2, O5+NE, 4, O5+ND, 4
    !byte O5+NC, 6, O4+NA, 4, O4+NG, 4
    !byte MEND
pat_gm3:
    !byte O4+NF, 6, O4+NG, 4, O4+NA, 4
    !byte O4+ND, 6, O4+NE, 4, O4+NF, 4
    !byte MEND
pat_gm4:
    !byte O4+NE, 6, O4+NF, 4, O4+NG, 4
    !byte O4+NA, 6, MREST, 8
    !byte MEND

pat_gbd:
    !byte O2+ND, 6, MDRUM, 4, MDRUM, 4
    !byte MEND
pat_gba:
    !byte O1+NA, 6, MDRUM, 4, MDRUM, 4
    !byte MEND
pat_gbc:
    !byte O2+NC, 6, MDRUM, 4, MDRUM, 4
    !byte MEND

; ============================================================
; the escape song - a fanfare climbing out into the light
; ============================================================
ord_wm: !word pat_wm1, pat_wm2, 0
ord_wb: !word pat_wbd, pat_wbd, pat_wba, pat_wbd, 0

pat_wm1:
    !byte O4+ND, 2, O4+NF, 2, O4+NA, 2, O5+ND, 2, O5+NC, 4, O5+ND, 4
    !byte O5+NE, 2, O5+NF, 2, O5+NE, 2, O5+ND, 2, O4+NA, 8
    !byte MEND
pat_wm2:
    !byte O4+NA, 2, O5+NC, 2, O5+ND, 2, O5+NE, 2, O5+NF, 4, O5+NE, 4
    !byte O5+ND, 12, MREST, 4
    !byte MEND

pat_wbd:
    !byte O2+ND, 4, MDRUM, 4, O2+ND, 4, MDRUM, 4
    !byte MEND
pat_wba:
    !byte O1+NA, 4, MDRUM, 4, O1+NA, 4, MDRUM, 4
    !byte MEND

; ============================================================
; the game over song - a slow dirge over the drone
; ============================================================
ord_lm: !word pat_lm1, pat_lm2, 0
ord_lb: !word pat_tb1, pat_tb1, 0

pat_lm1:
    !byte O4+ND, 4, O4+NC, 4, O3+NA, 8
    !byte O3+NG, 4, O3+NF, 4, O3+NE, 8
    !byte MEND
pat_lm2:
    !byte O3+NF, 4, O3+NE, 4, O3+ND, 8
    !byte O3+NE, 4, O3+ND, 12
    !byte MEND

!source "lib/acmelib/core/c64/tracker_vars.asm"
