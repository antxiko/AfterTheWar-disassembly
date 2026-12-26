; ==========================================================================
; AFTER THE WAR - MSX (Dinamic) - los dos bytes que sobran (cara B)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0c8d6


; ----------------------------------------------------------------------
; DATOS sobra: El ultimo byte de A1 y el de A2: cada fichero trae uno mas de
;   los 16.384 que se copian
;   0xc8d6..0xc8d8  (2 bytes)
DATA_sobra:
	defb 0d5h,0d5h	; c8d6
