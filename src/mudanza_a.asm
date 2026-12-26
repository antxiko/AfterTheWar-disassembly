; ==========================================================================
; AFTER THE WAR - MSX (Dinamic) - la mudanza final (cara A)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0dc0f


; ======================================================================
; CODIGO 0xdc0f..0xdc2e  (31 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== AFTER THE WAR: LA MUDANZA (CARA A) =====
; Lleva cada parte a su sitio y arranca. Viaja en A3, detras de su traslado, y se ejecuta aqui, en el primer byte libre detras del juego.
; La cuenta esta mal: el fichero trae 0x1C0F bytes de programa y aqui se copian 0x1E84. La copia sigue de largo y se escribe encima de estas
; mismas instrucciones. Al llegar al 0xED del ldir de 0xDC18 le pone lo que hay en 0xA509, un 0x80 que ha quedado alli de cargar A2; el ldir
; pasa a ser un add a,b y un or b, la copia se para sola y el programa sigue. Con otro numero en ese byte no arrancaria.
; ----------------------------------------------------------------------
mudanza:
	ld hl,088f1h		;dc0f   ; el resto de A3
	ld de,0c000h		;dc12   ; a 0xC000
	ld bc,01e84h		;dc15   ; 0x275 mas de los que hay
	ldir		;dc18   ; se borra a si mismo
	ld hl,00000h		;dc1a   ; lo que A2 dejo en la direccion 0
	ld de,08000h		;dc1d   ; a 0x8000: ya se puede pisar el BASIC
	ld bc,04000h		;dc20
	ldir		;dc23
	ld a,(0fa75h)		;dc25   ; la BIOS, otra vez en la pagina 0. El juego se busca la RAM de la 1 al arrancar
	out (0a8h),a		;dc28
	ei			;dc2a
	jp 0b5a4h		;dc2b   ; al programa de la primera parte
