; ==========================================================================
; AFTER THE WAR - MSX (Dinamic) - el principio del fichero A3 (cara A)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x088b8


; ======================================================================
; CODIGO 0x88b8..0x88d2  (26 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== AFTER THE WAR: EL PRINCIPIO DEL FICHERO A3 (CARA A) =====
; ----------------------------------------------------------------------
traslado:
	di			;88b8
	ld a,(0fa76h)		;88b9   ; la ranura secundaria con RAM
	ld (0ffffh),a		;88bc   ; a la ranura secundaria
	ld a,(0fa77h)		;88bf   ; RAM en las paginas 0 y 1, y ya no se vuelve al BASIC
	out (0a8h),a		;88c2
	ld hl,088d2h		;88c4   ; los 31 bytes de detras, el resto de este programa
	ld de,0dc0fh		;88c7   ; se apartan a donde acaba el juego: lo que viene ahora va a pisar esto
	ld bc,0001fh		;88ca
	ldir		;88cd
	jp 0dc0fh		;88cf
