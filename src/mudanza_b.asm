; ==========================================================================
; AFTER THE WAR - MSX (Dinamic) - la mudanza final (cara B)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0dcf0


; ======================================================================
; CODIGO 0xdcf0..0xdd0f  (31 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== AFTER THE WAR: LA MUDANZA (CARA B) =====
; Lleva cada parte a su sitio y arranca. Viaja en A3, detras de su traslado, y se ejecuta aqui, detras del juego.
; ----------------------------------------------------------------------
mudanza:
	ld hl,088f1h		;dcf0   ; el resto de A3
	ld de,0c000h		;dcf3   ; a 0xC000
	ld bc,01cefh		;dcf6   ; los que hay, justos: no llega hasta aqui
	ldir		;dcf9
	ld hl,00000h		;dcfb   ; lo que A2 dejo en la direccion 0
	ld de,08000h		;dcfe   ; a 0x8000: ya se puede pisar el BASIC
	ld bc,04000h		;dd01
	ldir		;dd04
	ld a,(0fa75h)		;dd06   ; la BIOS, otra vez en la pagina 0. El juego se busca la RAM de la 1 al arrancar
	out (0a8h),a		;dd09
	ei			;dd0b
	jp 0b3b0h		;dd0c   ; al programa de la segunda parte
