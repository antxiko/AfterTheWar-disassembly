; ==========================================================================
; AFTER THE WAR - MSX (Dinamic) - el principio del fichero A1 (igual en las dos caras)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x088b8


; ======================================================================
; CODIGO 0x88b8..0x88d6  (30 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== AFTER THE WAR: EL PRINCIPIO DEL FICHERO A1 =====
; Los ficheros A1, A2 y A3 se cargan en el mismo sitio, y cada uno trae delante quien lo quita de ahi. Es igual en las dos caras
; ----------------------------------------------------------------------
traslado:
	di			;88b8
	ld a,(0fa76h)		;88b9   ; la ranura secundaria con RAM
	ld (0ffffh),a		;88bc   ; a la ranura secundaria
	ld a,(0fa78h)		;88bf   ; RAM en la pagina 1; la 0 sigue siendo la BIOS
	out (0a8h),a		;88c2
	ld hl,088d6h		;88c4   ; lo que va detras de este programa
	ld de,04000h		;88c7   ; a 0x4000, donde el MSX tiene el BASIC
	ld bc,04000h		;88ca   ; 16.384 bytes
	ldir		;88cd
	ld a,(0fa75h)		;88cf   ; el BASIC, otra vez en su sitio, para seguir cargando
	out (0a8h),a		;88d2
	ei			;88d4
	ret			;88d5
