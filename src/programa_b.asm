; ==========================================================================
; AFTER THE WAR - MSX (Dinamic) - el programa de la segunda parte (cara B)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0b3b0


; ======================================================================
; CODIGO 0xb3b0..0xb46f  (191 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== AFTER THE WAR, SEGUNDA PARTE: EL PROGRAMA =====
; Con un arma pesada por el metro y una base: tres fases de 320 columnas (una columna son cuatro puntos). El motor es el de la primera
; parte con dos cosas mas: las piezas se pueden ver del reves y el disparo lo lleva la interrupcion, con dos sprites.
; ----------------------------------------------------------------------
arranca_juego:
	call arranca		;b3b0   ; pila nueva, RAM en la pagina 1 e interrupcion propia
	call prepara_pantalla		;b3b3   ; borra la pantalla y prepara las tablas de 0x6300 y 0x6200
partida_nueva:
	call menu		;b3b6   ; el menu; vuelve al elegir JUGAR, con la clave ya dada
	call prepara_sprites		;b3b9   ; los dos sprites del disparo
	xor a			;b3bc   ; no ha acabado
	ld (0b46fh),a		;b3bd   ; a acabada
	ld l,a			;b3c0
	ld h,l			;b3c1
	ld (0ce93h),hl		;b3c2   ; el recorrido, desde el principio
	ld (0b577h),hl		;b3c5   ; puntos a cero
	ld hl,00209h		;b3c8   ; el tiempo: 29
	ld (0b4eah),hl		;b3cb   ; a tiempo
	ld a,003h		;b3ce   ; tres vidas en la reserva
	ld (0bd5ch),a		;b3d0   ; a vidas
	ld (0bd5bh),a		;b3d3   ; y queda tiempo: vale con que no sea cero
	call pinta_tiempo		;b3d6   ; pinta el tiempo
vida_nueva:
	call calla		;b3d9   ; la interrupcion, sin sonido ni disparo mientras se prepara
	call prepara_fase		;b3dc   ; la fase en la que estaba, desde su principio
	call prepara_sonidos		;b3df   ; los sonidos
	call vacia_lista		;b3e2   ; nada que deshacer
	call prepara_protagonista		;b3e5   ; el protagonista
	call pinta_cargador		;b3e8   ; la barra del cargador
	call pinta_energia		;b3eb   ; la barra de energia
	call pinta_puntos		;b3ee   ; los puntos
	ld a,(0bd5ch)		;b3f1   ; vidas
	cp 0ffh		;b3f4   ; se han gastado las tres de la reserva y la primera
	jp z,final_partida		;b3f6   ; si vidas es 255
	call pinta_vidas		;b3f9   ; las vidas de la reserva
	call borra_blancos		;b3fc   ; ningun blanco para los disparos
	ld hl,0b772h		;b3ff   ; la interrupcion lleva ya el disparo y el sonido
	ld (0d7cah),hl		;b402   ; escribe dentro de la instruccion de 0xD7C9
	ld hl,0678eh		;b405   ; ni explosiones
	ld de,0678fh		;b408
	ld bc,0002fh		;b40b
	ld (hl),a			;b40e   ; 48 bytes
	ldir		;b40f

; ----------------------------------------------------------------------
; Una vuelta: volcar, deshacer lo dibujado y mover y dibujar cada cosa
; ----------------------------------------------------------------------
bucle:
	call vuelca		;b411   ; espera al barrido y pasa el bufer a la pantalla
	call deshace		;b414   ; repone lo que habia debajo de las figuras
	call protagonista		;b417   ; el protagonista
	call gasta_cargador		;b41a   ; lo gastado del cargador
	call gasta_energia		;b41d   ; y de la energia
	call bola		;b420   ; la bola que persigue
	call olvida_blancos		;b423   ; en tres sitios del recorrido, olvida los blancos
	call montacargas_mira		;b426   ; el montacargas
	call enemigos		;b429   ; los enemigos
	call balas		;b42c   ; sus balas
	call misil		;b42f   ; el misil del robot
	call explosiones		;b432   ; las explosiones
	call cuenta_tiempo		;b435   ; el tiempo
	call mira_robot		;b438   ; el decorado se para delante de cada robot
	ld hl,(0b951h)		;b43b   ; columnaProta
	ld de,003c0h		;b43e   ; el final del recorrido
	call compara_hl_de		;b441   ; columnaProta con la columna 0x3C0
	jr z,$+44		;b444   ; segunda parte acabada
	ld a,(0bb98h)		;b446   ; pausa?
	call mira_tecla		;b449
	call z,pausa_juego		;b44c   ; si esta pulsada
	ld a,(0bb99h)		;b44f   ; abandonar?
	call mira_tecla		;b452
	jp z,final_partida		;b455   ; si esta pulsada
	ld hl,0b4e9h		;b458   ; una vuelta mas: el tiempo baja cada 256
	inc (hl)			;b45b   ; un contador de un byte: da la vuelta cada 256
	ld a,(0bd5bh)		;b45c   ; quedaTiempo
	or a			;b45f
	jr z,$+21		;b460   ; se ha acabado
	ld a,(0b956h)		;b462   ; energia
	rla			;b465   ; el bit 7 lo pone la muerte del protagonista cuando acaba de parpadear
	jr nc,bucle		;b466   ; a bucle
	ld hl,0bd5ch		;b468   ; vidas
	dec (hl)			;b46b   ; una vida menos
	jp vida_nueva		;b46c   ; a empezar la fase otra vez

; ----------------------------------------------------------------------
; DATOS acabada: Con 1, se ha llegado al final
;   0xb46f..0xb470  (1 bytes)
DATA_acabada:
	defb 000h	; b46f

; ======================================================================
; CODIGO 0xb470..0xb4b6  (70 bytes)
; ======================================================================


recorrido_acabado:
	ld a,001h		;b470   ; llegar al final
	ld (0b46fh),a		;b472   ; a acabada
final_partida:
	ld hl,0d1beh		;b475   ; la interrupcion, solo con el sonido
	ld (0d7cah),hl		;b478   ; escribe dentro de la instruccion de 0xD7C9
	ld hl,00000h		;b47b   ; borra la ventana
	ld bc,00d00h		;b47e   ; 3.328 bytes: trece filas
	xor a			;b481
	call 00056h		;b482   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	ld a,(0bd5bh)		;b485   ; quedaTiempo
	and a			;b488   ; si queda tiempo, GAME  OVER, aunque se haya llegado al final
	jr nz,final_game_over		;b489   ; si quedaTiempo no es 0
	ld hl,0b4d4h		;b48b   ; SE ACABO EL TIEMPO
	jr final_mensaje		;b48e
final_game_over:
	ld hl,0b4c8h		;b490   ; textoGameOver
final_mensaje:
	call escribe_texto		;b493
	call espera_tecla_lib		;b496   ; espera una tecla
	call guarda_marcador		;b499   ; guarda el marcador
	call cls		;b49c   ; borra la pantalla
	ld a,(0b46fh)		;b49f   ; acabada
	or a			;b4a2   ; ha llegado al final?
	jr z,al_menu		;b4a3   ; si acabada es 0
	ld hl,0b4b6h		;b4a5   ; TO BE CONTINUED
	call escribe_texto		;b4a8   ; textoContinuara
	ld a,0ffh		;b4ab   ; una pausa larga antes de aceptar la tecla
	call pausa_veces		;b4ad
	call espera_tecla_lib		;b4b0
al_menu:
	jp partida_nueva		;b4b3

; ----------------------------------------------------------------------
; DATOS textoContinuara: TO BE CONTINUED, en la fila 6, columna 8. Los textos
;   llevan delante la fila y la columna, y acaban en 0
;   0xb4b6..0xb4c8  (18 bytes)
DATA_textoContinuara:
	defb 006h,008h	; b4b6
	defb 054h,04fh,020h,042h,045h,020h,043h,04fh,04eh,054h,049h,04eh,055h,045h,044h,000h	; b4b8  TO BE CONTINUED.

; ----------------------------------------------------------------------
; DATOS textoGameOver: GAME  OVER, con un tabulador en medio
;   0xb4c8..0xb4d4  (12 bytes)
DATA_textoGameOver:
	defb 006h,00bh	; b4c8
	defb 047h,041h,04dh,045h,009h,04fh,056h,045h,052h,000h	; b4ca  GAME.OVER.

; ----------------------------------------------------------------------
; DATOS textoTiempo: SE ACABO EL TIEMPO
;   0xb4d4..0xb4e9  (21 bytes)
DATA_textoTiempo:
	defb 006h,006h	; b4d4
	defb 053h,045h,020h,041h,043h,041h,042h,04fh,020h,045h,04ch,020h,054h,049h,045h,04dh,050h,04fh,000h	; b4d6  SE ACABO EL TIEMPO.

; ----------------------------------------------------------------------
; DATOS vueltas: Cuenta las vueltas del bucle, de 0 a 255
;   0xb4e9..0xb4ea  (1 bytes)
DATA_vueltas:
	defb 000h	; b4e9

; ----------------------------------------------------------------------
; DATOS tiempo: Unidades y decenas del tiempo: empieza en 29 y baja una cada
;   256 vueltas
;   0xb4ea..0xb4ec  (2 bytes)
DATA_tiempo:
	defb 000h,000h	; b4ea

; ======================================================================
; CODIGO 0xb4ec..0xb577  (139 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; En las columnas 0x140, 0x27F y 0x3C0 el decorado se para, y el robot empieza a pelear
; ----------------------------------------------------------------------
mira_robot:
	ld hl,(0ce93h)		;b4ec   ; columnaRecorrido
	ld de,00140h		;b4ef
	call compara_hl_de		;b4f2   ; columnaRecorrido con la columna 0x140
	jr z,mira_robot_primero		;b4f5   ; si columnaRecorrido es 320
	ld de,0027fh		;b4f7   ; el segundo
	call compara_hl_de		;b4fa   ; columnaRecorrido con la columna 0x27F
	jr z,mira_robot_parado		;b4fd   ; si columnaRecorrido es 639
	ld de,003c0h		;b4ff   ; y el tercero
	call compara_hl_de		;b502   ; columnaRecorrido con la columna 0x3C0
	ret nz			;b505   ; si columnaRecorrido no es 960
	jr mira_robot_parado		;b506
mira_robot_primero:
	ld a,(0cd4fh)		;b508   ; el primero, solo si sigue vivo
	or a			;b50b
	ret z			;b50c   ; si hayRobot es 0
mira_robot_parado:
	ld a,001h		;b50d
	ld (0cd50h),a		;b50f   ; a decoradoParado
	ret			;b512
cuenta_tiempo:
	ld a,(0b4e9h)		;b513   ; vueltas
	or a			;b516
	ret nz			;b517   ; cada 256 vueltas
	ld hl,0b4eah		;b518   ; tiempo
	ld a,(hl)			;b51b   ; las unidades
	inc hl			;b51c
	push af			;b51d   ; las dos cifras juntas: cero, se ha acabado
	or (hl)			;b51e   ; las decenas
	ld (0bd5bh),a		;b51f   ; a quedaTiempo
	pop af			;b522
	dec a			;b523   ; una unidad menos
	cp 0ffh		;b524   ; pasaba por cero
	jr nz,cuenta_tiempo_guarda		;b526
	dec (hl)			;b528   ; una decena menos
	ld a,009h		;b529   ; y las unidades vuelven a 9
cuenta_tiempo_guarda:
	dec hl			;b52b
	ld (hl),a			;b52c
	ld a,(0bd5bh)		;b52d   ; quedaTiempo
	or a			;b530
	ret z			;b531   ; si quedaTiempo es 0
pinta_tiempo:
	ld hl,00312h		;b532   ; fila 18, columna 3
	ld (04102h),hl		;b535   ; a fila del cursor
	ld hl,0b4ebh		;b538
	ld a,(hl)			;b53b   ; las decenas
	call pinta_cifra		;b53c
	ld a,03ah		;b53f   ; dos puntos
	call escribe_letra		;b541
	dec hl			;b544
	ld a,(hl)			;b545   ; y las unidades
	jp pinta_cifra		;b546
suma_puntos:
	ld hl,(0b577h)		;b549   ; DE, los puntos entre diez
	add hl,de			;b54c   ; sin mirar si pasa de 65.535
	ld (0b577h),hl		;b54d   ; a puntos
pinta_puntos:
	ld hl,00b14h		;b550   ; el 0 del final, fijo: fila 20, columna 11
	ld (04102h),hl		;b553   ; a fila del cursor
	xor a			;b556
	call pinta_cifra		;b557
	ld hl,(0b577h)		;b55a   ; puntos
	ld e,00ah		;b55d   ; desde la columna 10 hacia la izquierda
	ld b,005h		;b55f   ; cinco cifras
pinta_puntos_cifra:
	push bc			;b561
	ld bc,0000ah		;b562   ; entre diez
	call divide		;b565
	ld a,e			;b568   ; lo que queda, para la cifra siguiente
	ld (04103h),a		;b569   ; a columna del cursor
	ld a,(0411ah)		;b56c   ; el resto es la cifra
	call pinta_cifra		;b56f
	dec e			;b572   ; una columna a la izquierda
	pop bc			;b573
	djnz pinta_puntos_cifra		;b574
	ret			;b576

; ----------------------------------------------------------------------
; DATOS puntos: Los puntos entre diez
;   0xb577..0xb579  (2 bytes)
DATA_puntos:
	defb 000h,000h	; b577

; ======================================================================
; CODIGO 0xb579..0xb76e  (501 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; En las columnas 0x12E, 0x26E y 0x3AE quita los blancos que queden, antes de cada robot
; ----------------------------------------------------------------------
olvida_blancos:
	ld hl,(0ce93h)		;b579   ; columnaRecorrido
	ld de,003aeh		;b57c
	call compara_hl_de		;b57f   ; columnaRecorrido con la columna 0x3AE
	jr z,borra_blancos		;b582   ; si columnaRecorrido es 942
	ld de,0026eh		;b584
	call compara_hl_de		;b587   ; columnaRecorrido con la columna 0x26E
	jr z,borra_blancos		;b58a   ; si columnaRecorrido es 622
	ld de,0012eh		;b58c
	call compara_hl_de		;b58f   ; columnaRecorrido con la columna 0x12E
	ret nz			;b592   ; si columnaRecorrido no es 302
borra_blancos:
	ld hl,067e8h		;b593   ; los catorce de 0x67E8
	ld de,067e9h		;b596
	ld bc,00045h		;b599   ; 70 bytes
	xor a			;b59c
	di			;b59d   ; sin que la interrupcion dispare a medias
	ld (hl),a			;b59e
	ldir		;b59f
	ei			;b5a1
	ret			;b5a2
pausa_juego:
	ld hl,0d1beh		;b5a3   ; sin disparo
	ld (0d7cah),hl		;b5a6   ; escribe dentro de la instruccion de 0xD7C9
	call espera_tecla_lib		;b5a9   ; hasta que se pulse una tecla
	ld hl,0b772h		;b5ac
	ld (0d7cah),hl		;b5af   ; escribe dentro de la instruccion de 0xD7C9
	ret			;b5b2
pinta_energia:
	xor a			;b5b3
	ld (0ccdch),a		;b5b4   ; a espejo
	ld a,09bh		;b5b7   ; la pieza 0x9B, en la linea 128, columna 22
	ld hl,08016h		;b5b9
	jp pinta_pieza_en_pantalla		;b5bc
gasta_energia:
	ld a,(0b956h)		;b5bf   ; energia
	bit 7,a		;b5c2   ; a cero o muerto, no la toca
	ret nz			;b5c4   ; si el bit 7 de energia es 1
	neg		;b5c5   ; en positivo
	add a,020h		;b5c7   ; las lineas que faltan de 32
	ret z			;b5c9
	ld b,a			;b5ca   ; de la ultima linea de un caracter a la primera del de debajo hay 249 bytes
	ld de,000f9h		;b5cb
	ld hl,050b0h		;b5ce   ; la VRAM de la barra: fila 16, columna 22
borra_barra:
	ld a,l			;b5d1
	di			;b5d2
	out (099h),a		;b5d3   ; al VDP: el byte bajo de la direccion, o el valor
	ld a,h			;b5d5
	out (099h),a		;b5d6   ; y el byte alto, o el numero de registro
	xor a			;b5d8   ; una linea a cero
	out (098h),a		;b5d9   ; a la VRAM
	ei			;b5db
	ld a,l			;b5dc   ; en que linea del caracter esta
	and 007h		;b5dd
	cp 007h		;b5df   ; la ultima linea del caracter
	jr nz,borra_barra_sig		;b5e1
	add hl,de			;b5e3   ; a la fila de abajo
	djnz borra_barra		;b5e4
	ret			;b5e6
borra_barra_sig:
	inc hl			;b5e7
	djnz borra_barra		;b5e8
	ret			;b5ea
pinta_vidas:
	ld c,09dh		;b5eb   ; la pieza 0x9D, la figura del protagonista
	ld a,(0bd5ch)		;b5ed   ; vidas
	ld b,003h		;b5f0   ; tres sitios
	ld hl,07007h		;b5f2   ; linea 112, columna 7
pinta_vidas_una:
	or a			;b5f5
	jr nz,pinta_vidas_pon		;b5f6
	ld c,09eh		;b5f8   ; las que no hay, con la pieza 0x9E, un hueco
pinta_vidas_pon:
	push af			;b5fa
	push bc			;b5fb
	push hl			;b5fc
	ld a,c			;b5fd
	call pinta_pieza_en_pantalla		;b5fe
	pop hl			;b601
	ld a,l			;b602
	add a,003h		;b603   ; tres columnas a la derecha
	ld l,a			;b605
	pop bc			;b606
	pop af			;b607
	dec a			;b608   ; una vida menos que pintar
	djnz pinta_vidas_una		;b609
	ret			;b60b

; ----------------------------------------------------------------------
; La energia del robot o del zancudo, en la otra barra. A, las lineas que quedan
; ----------------------------------------------------------------------
barra_enemigo:
	push ix		;b60c
	call barra_enemigo_2		;b60e
	pop ix		;b611
	ret			;b613
barra_enemigo_2:
	cp 020h		;b614   ; llena
	jr c,barra_enemigo_gastada		;b616
	xor a			;b618
	ld (0ccdch),a		;b619   ; a espejo
	ld a,09ch		;b61c   ; la pieza 0x9C, en la linea 128, columna 25
	ld hl,08019h		;b61e
	jp pinta_pieza_en_pantalla		;b621
barra_enemigo_gastada:
	neg		;b624   ; las que le faltan
	add a,020h		;b626
	ld b,a			;b628
	ld hl,050c8h		;b629   ; fila 16, columna 25
	ld de,000f9h		;b62c
	jp borra_barra		;b62f

; ----------------------------------------------------------------------
; ===== EL PROTAGONISTA =====
; Se dibuja en dos figuras: el arma, con seis inclinaciones, y las piernas. El bit 7 de una figura la da vista en el espejo
; ----------------------------------------------------------------------
protagonista:
	ld a,(0d318h)		;b632   ; montacargas
	or a			;b635
	jp nz,montacargas_mueve		;b636   ; va en el montacargas
	ld a,(0b953h)		;b639   ; bajando
	or a			;b63c
	jr z,protagonista_teclas		;b63d   ; esta bajando de el?
	add a,002h		;b63f   ; dos lineas por vuelta
	ld (0b955h),a		;b641   ; a alturaProta
	cp 036h		;b644   ; hasta el suelo
	jr nz,protagonista_baja		;b646   ; si bajando + 2 no es 54
	ld a,08ch		;b648   ; el suelo que pisa tapa el hueco del montacargas
	ld hl,05808h		;b64a   ; linea 88, columna 8
	call pieza_recortada		;b64d   ; la pieza 140
	call pinta_pieza_mascara		;b650
	xor a			;b653
protagonista_baja:
	ld (0b953h),a		;b654   ; a bajando
	jp protagonista_muere		;b657
protagonista_teclas:
	ld a,(0b76eh)		;b65a   ; muriendo
	or a			;b65d
	jp nz,protagonista_muere		;b65e   ; muriendo, no hace caso
	call tecla_agacharse		;b661   ; agacharse?
	ld a,003h		;b664
	jr z,protagonista_agachado		;b666   ; si se pulsa agacharse
	ld a,(0b770h)		;b668   ; estaba agachado: de pie
	cp 003h		;b66b
	jr nz,protagonista_agachado		;b66d   ; si piernas no es 3
	xor a			;b66f
protagonista_agachado:
	ld (0b770h),a		;b670   ; a piernas
	cp 003h		;b673   ; agachado
	jr nz,protagonista_arma		;b675
	ld a,(0b771h)		;b677   ; lado
	or a			;b67a
	jr z,protagonista_mira_derecha		;b67b   ; y ademas la direccion a la que mira: se cubre
	call tecla_izquierda		;b67d
	jr z,protagonista_se_cubre		;b680   ; si se pulsa izquierda
	jr protagonista_arma		;b682
protagonista_mira_derecha:
	call tecla_derecha		;b684
	jr nz,protagonista_arma		;b687   ; si no se pulsa derecha
protagonista_se_cubre:
	ld a,006h		;b689   ; cubierto (6) no le hacen nada, pero no puede disparar
	ld (0b76fh),a		;b68b   ; a arma
	jr protagonista_muere		;b68e   ; a protagonista_muere
protagonista_arma:
	ld a,(0b76fh)		;b690   ; arma
	cp 006h		;b693
	jr nz,protagonista_sube_arma		;b695   ; si arma no es 6
	xor a			;b697   ; ya no se cubre: el arma, horizontal
	ld (0b76fh),a		;b698   ; a arma
protagonista_sube_arma:
	call tecla_arriba		;b69b
	jr nz,protagonista_baja_arma		;b69e   ; si no se pulsa arriba
	ld a,(0b76fh)		;b6a0   ; arma
	inc a			;b6a3   ; hasta la 5, que es vertical
	cp 006h		;b6a4
	jr c,protagonista_arma_pon		;b6a6   ; si arma + 1 < 6
	ld a,005h		;b6a8
protagonista_arma_pon:
	ld (0b76fh),a		;b6aa   ; a arma
protagonista_baja_arma:
	call tecla_abajo		;b6ad
	jr nz,protagonista_derecha		;b6b0   ; si no se pulsa abajo
	ld a,(0b76fh)		;b6b2   ; arma
	dec a			;b6b5   ; hasta la 0, horizontal
	cp 006h		;b6b6
	jr c,protagonista_arma_pon_2		;b6b8   ; si arma - 1 < 6
	xor a			;b6ba
protagonista_arma_pon_2:
	ld (0b76fh),a		;b6bb   ; a arma
protagonista_derecha:
	call tecla_derecha		;b6be
	jr nz,protagonista_izquierda		;b6c1   ; si no se pulsa derecha
	call otro_paso		;b6c3   ; un paso
	xor a			;b6c6   ; mira a la derecha
	ld (0b771h),a		;b6c7   ; a lado
	ld hl,(0b951h)		;b6ca   ; columnaProta
	inc hl			;b6cd   ; una columna mas
	ld (0b951h),hl		;b6ce   ; a columnaProta
	ex de,hl			;b6d1   ; DE, su columna; HL, la que entra
	ld hl,(0ce93h)		;b6d2   ; columnaRecorrido
	and a			;b6d5   ; sin acarreo, para restar
	sbc hl,de		;b6d6   ; a que distancia esta
	ld a,l			;b6d8
	cp 021h		;b6d9   ; a 32 columnas del borde derecho, corre el decorado
	call c,corre_decorado		;b6db
protagonista_izquierda:
	call tecla_izquierda		;b6de
	jr nz,protagonista_muere		;b6e1   ; si no se pulsa izquierda
	call otro_paso		;b6e3
	ld a,080h		;b6e6   ; mira a la izquierda
	ld (0b771h),a		;b6e8   ; a lado
	ld hl,(0ce93h)		;b6eb   ; columnaRecorrido
	ld de,(0b951h)		;b6ee   ; columnaProta
	and a			;b6f2   ; sin acarreo, para restar
	sbc hl,de		;b6f3
	ld a,l			;b6f5
	cp 040h		;b6f6   ; el borde izquierdo de la ventana
	jr z,protagonista_muere		;b6f8   ; si columnaRecorrido - columnaProta es 64
	ex de,hl			;b6fa
	dec hl			;b6fb   ; una columna menos
	ld (0b951h),hl		;b6fc   ; a columnaProta
protagonista_muere:
	ld a,(0b76eh)		;b6ff   ; muriendo
	or a			;b702
	jr z,pinta_protagonista		;b703   ; si muriendo es 0
	dec a			;b705   ; le quedan estas vueltas
	ld (0b76eh),a		;b706   ; a muriendo
	jr nz,protagonista_parpadea		;b709   ; si muriendo - 1 no es 0
	cpl			;b70b   ; 0xFF: vida perdida
	ld (0b956h),a		;b70c   ; a energia
protagonista_parpadea:
	rra			;b70f   ; una vuelta si y otra no
	ld hl,0d0ech		;b710
	jr c,protagonista_parpadea_2		;b713   ; un ret en vez de la rutina que pinta
	ld hl,0cd51h		;b715   ; unRet
protagonista_parpadea_2:
	ld (0cccfh),hl		;b718   ; en el call de 0xCCCE
pinta_protagonista:
	ld de,(0b951h)		;b71b   ; columnaProta
	call columna_en_ventana		;b71f   ; donde cae en la ventana columnaProta
	ld (0b954h),a		;b722   ; a columnaVentana
	ld a,(0b955h)		;b725   ; alturaProta
	ld d,a			;b728   ; altura
	ld a,(0b771h)		;b729   ; lado
	ld c,a			;b72c   ; guarda el lado
	ld a,(0b770h)		;b72d   ; piernas
	push af			;b730
	or c			;b731   ; las piernas, con el lado al que mira
	add a,007h		;b732   ; desde la figura 7
	call dibuja_figura		;b734
	pop af			;b737
	cp 003h		;b738
	jr nz,pinta_protagonista_arma		;b73a
	ld a,d			;b73c   ; agachado, el arma va ocho lineas mas abajo
	add a,008h		;b73d
	ld d,a			;b73f
pinta_protagonista_arma:
	ld a,(0b76fh)		;b740   ; arma
	or c			;b743   ; el arma: figuras 0 a 6
	call dibuja_figura		;b744
	ld hl,0d0ech		;b747
	ld (0cccfh),hl		;b74a   ; escribe dentro de la instruccion de 0xCCCE
	ret			;b74d
otro_paso:
	ld a,(0b770h)		;b74e   ; piernas
	inc a			;b751
	cp 003h		;b752   ; tres figuras de andar
	jr c,otro_paso_pon		;b754   ; si piernas + 1 < 3
	xor a			;b756
otro_paso_pon:
	ld (0b770h),a		;b757   ; a piernas
	ret			;b75a

; ----------------------------------------------------------------------
; Lo que mata de un golpe pasa por aqui: tocar a un enemigo, el misil, la bola, o quedarse sin energia
; ----------------------------------------------------------------------
pierde_vida:
	ld a,(0b76eh)		;b75b   ; muriendo
	or a			;b75e
	ret nz			;b75f   ; ya se esta muriendo
	ld a,00ch		;b760   ; parpadea doce vueltas
	ld (0b76eh),a		;b762   ; a muriendo
	push hl			;b765
	ld hl,0d1beh		;b766   ; y la interrupcion deja de disparar
	ld (0d7cah),hl		;b769   ; escribe dentro de la instruccion de 0xD7C9
	pop hl			;b76c
	ret			;b76d

; ----------------------------------------------------------------------
; DATOS muriendo: Vueltas que le quedan de parpadeo; 0, vivo
;   0xb76e..0xb76f  (1 bytes)
DATA_muriendo:
	defb 000h	; b76e

; ----------------------------------------------------------------------
; DATOS arma: Inclinacion del arma, de 0 (horizontal) a 5 (vertical); 6, se
;   cubre
;   0xb76f..0xb770  (1 bytes)
DATA_arma:
	defb 000h	; b76f

; ----------------------------------------------------------------------
; DATOS piernas: La figura de andar, de 0 a 2; 3, agachado
;   0xb770..0xb771  (1 bytes)
DATA_piernas:
	defb 000h	; b770

; ----------------------------------------------------------------------
; DATOS lado: 0, mira a la derecha; 0x80, a la izquierda
;   0xb771..0xb772  (1 bytes)
DATA_lado:
	defb 000h	; b771

; ======================================================================
; CODIGO 0xb772..0xb795  (35 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL DISPARO =====
; Lo lleva la interrupcion: mientras se aprieta la tecla, un disparo cada cinco cuadros. No hay bala que viaje: en el mismo cuadro se
; sigue la linea hasta el primer blanco, el suelo o el borde, y ahi se pone un sprite.
; ----------------------------------------------------------------------
interrupcion_juego:
	ex af,af'			;b772
	exx			;b773
	push af			;b774
	ld a,(0ccdch)		;b775   ; el programa puede estar dibujando algo al reves
	ld (0b795h),a		;b778   ; a espejoGuardado
	push bc			;b77b
	push de			;b77c
	push hl			;b77d
	exx			;b77e
	ex af,af'			;b77f
	call disparo		;b780
	call sonidos_cuadro		;b783   ; y los sonidos
	exx			;b786   ; y todo como estaba
	ex af,af'			;b787
	pop hl			;b788
	pop de			;b789
	pop bc			;b78a
	ld a,(0b795h)		;b78b   ; espejoGuardado
	ld (0ccdch),a		;b78e   ; a espejo
	pop af			;b791
	ex af,af'			;b792
	exx			;b793
	ret			;b794

; ----------------------------------------------------------------------
; ESPEJO 0xb795..0xb796  (1 bytes): Lo que habia en 0xCCDC al entrar la interrupcion
; ----------------------------------------------------------------------
	org 0x0b796

; ======================================================================
; CODIGO 0xb796..0xb8a8  (274 bytes)
; ======================================================================


disparo:
	ld a,(0b94fh)		;b796   ; recarga
	or a			;b799
	jr z,disparo_tecla		;b79a   ; esta recargando?
	dec a			;b79c   ; un cuadro menos de recarga
	ld (0b94fh),a		;b79d   ; a recarga
	ret nz			;b7a0   ; veinte cuadros
	ld a,00dh		;b7a1   ; otros trece disparos
	ld (0b950h),a		;b7a3   ; a cargador
	xor a			;b7a6
	ld (0ccdch),a		;b7a7   ; a espejo
	call pinta_cargador		;b7aa   ; la barra, llena
disparo_tecla:
	call tecla_disparo		;b7ad
	jr z,disparo_cuenta		;b7b0   ; si se pulsa disparar
	ld a,(0b8a8h)		;b7b2   ; sin apretar, sigue la cuenta
	or a			;b7b5
	ret z			;b7b6   ; si cadencia es 0
	dec a			;b7b7   ; uno menos
	ld (0b8a8h),a		;b7b8   ; a cadencia
	ret			;b7bb
disparo_cuenta:
	ld a,(0b8a8h)		;b7bc   ; cadencia
	or a			;b7bf
	jr z,disparo_sale		;b7c0   ; si cadencia es 0
	dec a			;b7c2   ; uno menos
	ld (0b8a8h),a		;b7c3   ; a cadencia
	ret			;b7c6
disparo_sale:
	ld a,004h		;b7c7   ; uno cada cinco cuadros
	ld (0b8a8h),a		;b7c9   ; a cadencia
	ld a,(0b76fh)		;b7cc   ; arma
	cp 006h		;b7cf
	ret z			;b7d1   ; cubierto no dispara
	add a,a			;b7d2
	add a,a			;b7d3   ; cuatro datos por inclinacion
	ld hl,0b8c8h		;b7d4   ; bocas
	call suma_a_hl		;b7d7   ; el dato que toca de bocas
	ld a,(0b771h)		;b7da   ; lado
	or a			;b7dd
	ld a,(hl)			;b7de
	push af			;b7df
	jr z,disparo_boca		;b7e0   ; si lado es 0
	neg		;b7e2   ; mirando a la izquierda, al reves
	add a,006h		;b7e4   ; seis columnas menos la suya
disparo_boca:
	ld c,a			;b7e6
	ld a,(0b954h)		;b7e7   ; columnaVentana
	add a,c			;b7ea
	ld (0b8a9h),a		;b7eb   ; a disparoSitio
	inc hl			;b7ee   ; la columna de la boca del arma
	ld a,(0b770h)		;b7ef   ; piernas
	cp 003h		;b7f2
	ld a,(hl)			;b7f4
	jr nz,disparo_altura		;b7f5   ; si piernas no es 3
	add a,008h		;b7f7   ; ocho lineas mas abajo si esta agachado
disparo_altura:
	ld c,a			;b7f9
	ld a,(0b955h)		;b7fa   ; alturaProta
	add a,c			;b7fd
	ld (0b8aah),a		;b7fe
	inc hl			;b801
	pop af			;b802
	ld a,(hl)			;b803
	jr z,disparo_avance		;b804
	neg		;b806   ; y el avance, tambien al reves
disparo_avance:
	ld (0b8abh),a		;b808   ; a disparoAvance
	inc hl			;b80b
	ld a,(hl)			;b80c
	ld (0b8ach),a		;b80d
	ld a,(0b8a9h)		;b810   ; dentro de la ventana?
	dec a			;b813   ; de la 1 a la 62
	cp 03eh		;b814
	inc a			;b816
	call c,pinta_fogonazo		;b817   ; el fogonazo
	ld a,001h		;b81a   ; el sonido del disparo
	call toca_sonido		;b81c
	ld a,(0b950h)		;b81f   ; cargador
	dec a			;b822   ; uno menos en el cargador
	ld (0b950h),a		;b823   ; a cargador
	jr nz,disparo_linea		;b826   ; si cargador - 1 no es 0
	ld a,014h		;b828   ; vacio: a recargar
	ld (0b94fh),a		;b82a   ; a recarga
disparo_linea:
	ld de,(0b8abh)		;b82d   ; disparoAvance
disparo_paso:
	push de			;b831
	call busca_blanco		;b832   ; da en un blanco?
	pop de			;b835
	jr c,disparo_fin		;b836   ; si da en un blanco
	ld a,(0b8a9h)		;b838   ; un paso mas
	add a,e			;b83b   ; columna
	ld (0b8a9h),a		;b83c   ; a disparoSitio
	ld a,(0b8aah)		;b83f
	add a,d			;b842   ; linea
	ld (0b8aah),a		;b843
	sub 004h		;b846
	cp 064h		;b848   ; se sale por arriba o por abajo
	jr c,disparo_dentro		;b84a
	ld a,004h		;b84c   ; en la 4, arriba del todo
	ld (0b8aah),a		;b84e
	call disparo_recorta		;b851
	jr disparo_fin		;b854
disparo_dentro:
	call disparo_recorta		;b856
	jr c,disparo_paso		;b859
disparo_fin:
	jp pinta_impacto		;b85b

; ----------------------------------------------------------------------
; Carry si la columna esta en la ventana; si no, la deja en el borde
; ----------------------------------------------------------------------
disparo_recorta:
	ld a,(0b8a9h)		;b85e   ; disparoSitio
	dec a			;b861   ; de la 1 a la 62
	cp 03eh		;b862
	inc a			;b864
	ret c			;b865   ; si disparoSitio - 1 < 62
	dec a			;b866
	cp 0c8h		;b867   ; por cual de los dos lados
	ld a,03fh		;b869
	jr c,disparo_recorta_pon		;b86b   ; si disparoSitio - 1 + 1 - 1 < 200
	ld a,001h		;b86d
disparo_recorta_pon:
	ld (0b8a9h),a		;b86f   ; a disparoSitio
	and a			;b872
	ret			;b873

; ----------------------------------------------------------------------
; Catorce blancos de cinco bytes: lo que aguanta, columna y linea de una esquina y de la otra. Carry si el disparo da en uno
; ----------------------------------------------------------------------
busca_blanco:
	ld b,00eh		;b874   ; catorce
	ld de,00005h		;b876
	ld ix,067e8h		;b879   ; el primero, el lanzamisiles del robot
busca_blanco_uno:
	ld a,(ix+000h)		;b87d
	or a			;b880   ; no hay
	jr z,busca_blanco_sig		;b881   ; si tipo es 0
	ld a,(0b8a9h)		;b883   ; disparoSitio
	cp (ix+001h)		;b886   ; a su izquierda
	jr c,busca_blanco_sig		;b889   ; si disparoSitio < lo que aguanta
	cp (ix+003h)		;b88b   ; a su derecha
	jr nc,busca_blanco_sig		;b88e   ; si disparoSitio >= cada cuanto dispara
	ld a,(0b8aah)		;b890
	cp (ix+002h)		;b893   ; por encima
	jr c,busca_blanco_sig		;b896
	cp (ix+004h)		;b898   ; por debajo
	jr nc,busca_blanco_sig		;b89b
	dec (ix+000h)		;b89d   ; uno menos
	scf			;b8a0   ; acarreo: ha dado
	ret			;b8a1
busca_blanco_sig:
	add ix,de		;b8a2
	djnz busca_blanco_uno		;b8a4   ; 14 veces
	and a			;b8a6
	ret			;b8a7

; ----------------------------------------------------------------------
; DATOS cadencia: Cuadros que faltan para el siguiente disparo
;   0xb8a8..0xb8a9  (1 bytes)
DATA_cadencia:
	defb 000h	; b8a8

; ----------------------------------------------------------------------
; DATOS disparoSitio: Columna y linea por donde va
;   0xb8a9..0xb8ab  (2 bytes)
DATA_disparoSitio:
	defb 000h,000h	; b8a9

; ----------------------------------------------------------------------
; DATOS disparoAvance: Lo que avanza en cada paso: columnas y lineas
;   0xb8ab..0xb8ad  (2 bytes)
DATA_disparoAvance:
	defb 000h,000h	; b8ab

; ======================================================================
; CODIGO 0xb8ad..0xb8c8  (27 bytes)
; ======================================================================


pinta_fogonazo:
	xor a			;b8ad
pinta_chispa:
	add a,043h		;b8ae   ; cual de los dos sprites
	ld hl,(0b8a9h)		;b8b0   ; disparoSitio
	dec h			;b8b3   ; cuatro lineas mas arriba
	dec h			;b8b4
	dec h			;b8b5
	dec h			;b8b6
	dec l			;b8b7   ; y una columna a la izquierda
	push af			;b8b8
	xor a			;b8b9
	ld (0ccdch),a		;b8ba   ; a espejo
	pop af			;b8bd
	jp pone_sprite		;b8be
pinta_impacto:
	ld a,(0b8a9h)		;b8c1   ; disparoSitio
	and 001h		;b8c4   ; el sprite, segun la columna
	jr pinta_chispa		;b8c6

; ----------------------------------------------------------------------
; DATOS bocas: Las seis inclinaciones: columna y linea de la boca, y lo que
;   avanza el disparo en columnas y en lineas
;   0xb8c8..0xb8e0  (24 bytes)
DATA_bocas:
	defb 00ah,010h,005h,000h	; b8c8
	defb 009h,007h,004h,0feh	; b8cc
	defb 00ah,001h,003h,0fch	; b8d0
	defb 008h,0fdh,002h,0fah	; b8d4
	defb 005h,0f9h,001h,0fah	; b8d8
	defb 002h,0f2h,000h,0fah	; b8dc

; ======================================================================
; CODIGO 0xb8e0..0xb94f  (111 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; DE, una columna del recorrido; devuelve en E y en A la de la ventana. La que entra por la derecha es la 64
; ----------------------------------------------------------------------
columna_en_ventana:
	ld hl,(0ce93h)		;b8e0   ; columnaRecorrido
	and a			;b8e3   ; sin acarreo, para restar
	sbc hl,de		;b8e4
	ld a,040h		;b8e6
	sub l			;b8e8   ; 64 menos lo que los separa
	jr nc,columna_en_ventana_fin		;b8e9
	add a,050h		;b8eb
columna_en_ventana_fin:
	ld e,a			;b8ed
	ret			;b8ee
tecla_disparo:
	ld a,(0bb96h)		;b8ef
	call mira_tecla		;b8f2
	ret z			;b8f5   ; si esta pulsada
	ld a,048h		;b8f6   ; el boton del mando dispara siempre, sea cual sea la tecla elegida
	jp mira_tecla		;b8f8   ; la tecla 72
tecla_derecha:
	ld a,(0bb95h)		;b8fb
	jp mira_tecla		;b8fe
tecla_izquierda:
	ld a,(0bb94h)		;b901
	jp mira_tecla		;b904
tecla_arriba:
	ld a,(0bb92h)		;b907   ; teclas
	jp mira_tecla		;b90a
tecla_abajo:
	ld a,(0bb93h)		;b90d
	jp mira_tecla		;b910
tecla_agacharse:
	ld a,(0bb97h)		;b913
	jp mira_tecla		;b916
prepara_protagonista:
	ld hl,(0ce93h)		;b919   ; en la columna 8 de la ventana
	ld de,00038h		;b91c
	and a			;b91f   ; sin acarreo, para restar
	sbc hl,de		;b920
	ld (0b951h),hl		;b922   ; a columnaProta
	ld a,036h		;b925   ; de pie en el suelo
	ld (0b955h),a		;b927   ; a alturaProta
	xor a			;b92a   ; todo lo demas, a cero
	ld (0b94fh),a		;b92b   ; a recarga
	ld (0b76eh),a		;b92e   ; a muriendo
	ld (0b76fh),a		;b931   ; a arma
	ld (0b770h),a		;b934   ; a piernas
	ld (0d318h),a		;b937   ; a montacargas
	ld (0b771h),a		;b93a   ; a lado
	ld (0d3a8h),a		;b93d   ; a bolaCuenta
	cpl			;b940
	ld (0be8eh),a		;b941   ; no hay misil
	ld a,020h		;b944   ; 32
	ld (0b956h),a		;b946   ; 32 lineas de energia
	ld a,00dh		;b949   ; trece
	ld (0b950h),a		;b94b   ; trece disparos en el cargador
	ret			;b94e

; ----------------------------------------------------------------------
; DATOS recarga: Cuadros que faltan para tener el cargador lleno
;   0xb94f..0xb950  (1 bytes)
DATA_recarga:
	defb 000h	; b94f

; ----------------------------------------------------------------------
; DATOS cargador: Disparos que quedan
;   0xb950..0xb951  (1 bytes)
DATA_cargador:
	defb 000h	; b950

; ----------------------------------------------------------------------
; DATOS columnaProta: Su columna en el recorrido
;   0xb951..0xb953  (2 bytes)
DATA_columnaProta:
	defb 000h,000h	; b951

; ----------------------------------------------------------------------
; DATOS bajando: La altura por la que va al bajar del montacargas; 0, en el
;   suelo
;   0xb953..0xb954  (1 bytes)
DATA_bajando:
	defb 000h	; b953

; ----------------------------------------------------------------------
; DATOS columnaVentana: Su columna en la ventana
;   0xb954..0xb955  (1 bytes)
DATA_columnaVentana:
	defb 000h	; b954

; ----------------------------------------------------------------------
; DATOS alturaProta: La linea de arriba de la figura. En el suelo, 54
;   0xb955..0xb956  (1 bytes)
DATA_alturaProta:
	defb 000h	; b955

; ----------------------------------------------------------------------
; DATOS energia: Lineas de la barra: una por bala. 0xFF: ha muerto
;   0xb956..0xb957  (1 bytes)
DATA_energia:
	defb 000h	; b956

; ======================================================================
; CODIGO 0xb957..0xb97a  (35 bytes)
; ======================================================================


prepara_sprites:
	ld a,043h		;b957   ; las piezas 0x43 y 0x44, de sprites
	call pieza		;b959   ; la pieza 67
	ld hl,03800h		;b95c
	call pieza_a_sprite		;b95f
	ld a,044h		;b962
	call pieza		;b964   ; la pieza 68
	ld hl,03808h		;b967
	call pieza_a_sprite		;b96a
	ld hl,0b97ah		;b96d   ; y sus atributos, fuera de la vista y en rojo
	ld de,01b00h		;b970   ; a la tabla de sprites, 0x1B00
	ld bc,00008h		;b973
	call 0005ch		;b976   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ret			;b979

; ----------------------------------------------------------------------
; DATOS spritesDatos: Los atributos de los dos sprites: linea 209 (no se ve),
;   columna, dibujo y color
;   0xb97a..0xb982  (8 bytes)
DATA_spritesDatos:
	defb 0d1h,000h,000h,006h	; b97a
	defb 0d1h,000h,001h,006h	; b97e

; ======================================================================
; CODIGO 0xb982..0xb9e8  (102 bytes)
; ======================================================================


pieza_a_sprite:
	ld (0f977h),hl		;b982   ; a el puntero
	ld a,0c9h		;b985   ; un ret detras de poner la direccion: 0xD63E solo la coloca
	ld (0d64bh),a		;b987   ; escribe dentro de la instruccion de 0xD64B
	call vpoke		;b98a
	ld a,03ah		;b98d
	ld (0d64bh),a		;b98f   ; escribe dentro de la instruccion de 0xD64B
	ld b,008h		;b992
pieza_a_sprite_linea:
	ld a,(de)			;b994
	ld (0f975h),a		;b995   ; a el valor (o la columna)
	di			;b998
	call vpoke_2		;b999
	ei			;b99c   ; ocho lineas: la pieza mide un caracter
	inc de			;b99d   ; salta la mascara
	inc de			;b99e
	djnz pieza_a_sprite_linea		;b99f   ; 8 veces
	ret			;b9a1
pone_sprite:
	sub 043h		;b9a2   ; A, 0x43 o 0x44; H, la linea; L, la columna
	and 001h		;b9a4
	add a,a			;b9a6   ; cuatro bytes por sprite
	add a,a			;b9a7
	ld e,a			;b9a8
	ld d,000h		;b9a9
	push hl			;b9ab   ; 0x1B00 con el bit de escribir
	ld hl,05b00h		;b9ac
	add hl,de			;b9af
	ex de,hl			;b9b0
	di			;b9b1
	call direccion_vram		;b9b2
	pop hl			;b9b5
	ld a,h			;b9b6
	out (098h),a		;b9b7   ; a la VRAM
	ld a,l			;b9b9
	add a,a			;b9ba   ; de columnas a puntos
	add a,a			;b9bb   ; por cuatro
	out (098h),a		;b9bc   ; a la VRAM
	ei			;b9be
	ret			;b9bf
direccion_vram:
	ld a,e			;b9c0
	out (099h),a		;b9c1   ; al VDP: el byte bajo de la direccion, o el valor
	ld a,d			;b9c3
	out (099h),a		;b9c4   ; y el byte alto, o el numero de registro
	ret			;b9c6

; ----------------------------------------------------------------------
; A, el numero del sonido. El bit 7 de su direccion dice en cual de las dos voces suena
; ----------------------------------------------------------------------
toca_sonido:
	add a,a			;b9c7
	ld hl,0b9e8h		;b9c8   ; sonidos
	call suma_a_hl		;b9cb   ; el dato que toca de sonidos
	ld a,(hl)			;b9ce   ; HL = la palabra que hay ahi
	inc hl			;b9cf
	ld h,(hl)			;b9d0
	ld l,a			;b9d1
	bit 7,h		;b9d2
	res 7,h		;b9d4
	jr z,toca_en_voz_b		;b9d6
	ld (0d1adh),hl		;b9d8   ; a pVozA
	xor a			;b9db
	ld (0d1b2h),a		;b9dc   ; a esperaVozA
	ret			;b9df
toca_en_voz_b:
	ld (0d1afh),hl		;b9e0   ; a pVozB
	xor a			;b9e3
	ld (0d1b3h),a		;b9e4   ; a esperaVozB
	ret			;b9e7

; ----------------------------------------------------------------------
; DATOS sonidos: Los cinco sonidos. El 3 y el 4 no los pide nadie
;   0xb9e8..0xb9f2  (10 bytes)
DATA_sonidos:
	defw 0e0e0h,06140h,0e162h,06172h,0618ah	; b9e8

; ======================================================================
; CODIGO 0xb9f2..0xba38  (70 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; A, una pieza con mascara o sin ella; H, la linea; L, el caracter. Directa a la VRAM, sin colores
; ----------------------------------------------------------------------
pinta_pieza_en_pantalla:
	ld b,l			;b9f2   ; da la vuelta a los dos
	ld l,h			;b9f3
	ld h,b			;b9f4
	push hl			;b9f5
	call pieza		;b9f6
	pop hl			;b9f9
	ld (0f975h),hl		;b9fa   ; a el valor (o la columna)
	ld (0f977h),de		;b9fd   ; a el puntero
	ld h,000h		;ba01
	ld l,b			;ba03   ; alto
	ld (0f97dh),hl		;ba04   ; a el alto
	ld l,c			;ba07
	ld (0f97fh),hl		;ba08   ; a el ancho
	ld a,0c9h		;ba0b   ; un ret en vez de lo que venia detras: los colores
	ld (0d58eh),a		;ba0d   ; escribe dentro de la instruccion de 0xD58E
	call pinta_pieza_lib		;ba10   ; con el alto y el ancho en los parametros de la biblioteca
	ld a,07ch		;ba13
	ld (0d58eh),a		;ba15   ; escribe dentro de la instruccion de 0xD58E
	ret			;ba18

; ----------------------------------------------------------------------
; ===== EL MENU =====
; ----------------------------------------------------------------------
menu:
	call cls		;ba19
	call pinta_menu		;ba1c
menu_mira:
	ld a,001h		;ba1f   ; 1: jugar
	call mira_tecla		;ba21   ; la tecla 1
	jr z,$+21		;ba24   ; si esta pulsada
	ld a,002h		;ba26   ; 2: elegir las teclas
	call mira_tecla		;ba28   ; la tecla 2
	call z,elige_teclas		;ba2b   ; si esta pulsada
	ld a,003h		;ba2e   ; 3: el mando
	call mira_tecla		;ba30   ; la tecla 3
	call z,elige_mando		;ba33   ; si esta pulsada
	jr menu_mira		;ba36

; ----------------------------------------------------------------------
; DATOS claveDada: Con 1, ya se ha dado la clave: no se vuelve a pedir
;   0xba38..0xba39  (1 bytes)
DATA_claveDada:
	defb 000h	; ba38

; ======================================================================
; CODIGO 0xba39..0xba65  (44 bytes)
; ======================================================================


menu_a_jugar:
	ld a,(0ba38h)		;ba39   ; claveDada
	and a			;ba3c   ; ya dada
	jr nz,menu_a_jugar_2		;ba3d   ; si claveDada no es 0
	call pide_clave		;ba3f
	ld a,001h		;ba42
	ld (0ba38h),a		;ba44   ; a claveDada
menu_a_jugar_2:
	call cls		;ba47   ; otra vez la pantalla vacia
	jp pinta_marcador		;ba4a   ; el marcador, que se queda puesto toda la partida
pide_clave:
	ld hl,0ba65h		;ba4d   ; CLAVE DE ACCESO:
	call escribe_texto		;ba50   ; textoClave
	call input_numero		;ba53   ; cinco cifras
	ld de,02c9fh		;ba56   ; 0x2C9F: 11423
	call compara_hl_de		;ba59
	ret z			;ba5c
	ld hl,0ba78h		;ba5d   ; si no, borra lo escrito y vuelve a pedirla. Sin limite de veces
	call escribe_texto		;ba60   ; textoBorraClave
	jr pide_clave		;ba63

; ----------------------------------------------------------------------
; DATOS textoClave: CLAVE DE ACCESO:, en la fila 14, columna 5
;   0xba65..0xba78  (19 bytes)
DATA_textoClave:
	defb 00eh,005h	; ba65
	defb 043h,04ch,041h,056h,045h,020h,044h,045h,020h,041h,043h,043h,045h,053h,04fh,03ah,000h	; ba67  CLAVE DE ACCESO:.

; ----------------------------------------------------------------------
; DATOS textoBorraClave: Seis espacios en la columna 20
;   0xba78..0xba81  (9 bytes)
DATA_textoBorraClave:
	defb 00eh,014h	; ba78
	defb 020h,020h,020h,020h,020h,020h,000h	; ba7a

; ======================================================================
; CODIGO 0xba81..0xbb09  (136 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; Pone la palanca como direcciones y pide las otras cuatro teclas
; ----------------------------------------------------------------------
elige_mando:
	ld hl,0bb9ah		;ba81   ; teclasMando
	ld de,0bb92h		;ba84   ; teclas
	ld bc,00005h		;ba87   ; cinco bytes, y la palanca son cuatro: el quinto es el 0x21 de la instruccion de 0xBB9E, y por un momento es la tecla de disparo
	ldir		;ba8a
	xor a			;ba8c
	ld (0bb3fh),a		;ba8d   ; un 0 corta el rotulo de pedir delante de ARRIBA
	ld ix,0bb96h		;ba90   ; desde la quinta
	ld hl,0bb27h		;ba94   ; textoPulsa
	call escribe_texto		;ba97   ; textoPulsa
	ld b,004h		;ba9a   ; cuatro teclas
	ld hl,0bb67h		;ba9c   ; desde DISPARO
elige_mando_una:
	push bc			;ba9f
	call escribe_texto		;baa0
	push hl			;baa3
	ld a,014h		;baa4   ; una pausa contra los rebotes
	call pausa_veces		;baa6
elige_mando_espera:
	call espera_una_tecla		;baa9
	cp (ix-001h)		;baac   ; que no sea la que se acaba de dar
	jr z,elige_mando_espera		;baaf
	ld (ix+000h),a		;bab1
	inc ix		;bab4
	ld a,028h		;bab6   ; 40 veces 27 milisegundos
	call pausa_veces		;bab8   ; una pausa contra los rebotes
	pop hl			;babb
	pop bc			;babc
	djnz elige_mando_una		;babd
	ld a,041h		;babf   ; repone la A de ARRIBA
	ld (0bb3fh),a		;bac1
	ld hl,0bb09h		;bac4   ; y borra la linea
	jp escribe_texto		;bac7   ; textoBorra
elige_teclas:
	ld b,008h		;baca   ; las ocho
	ld ix,0bb92h		;bacc   ; teclas
	ld hl,0bb27h		;bad0   ; textoPulsa
elige_teclas_una:
	push bc			;bad3
	call escribe_texto		;bad4
	push hl			;bad7
	ld a,014h		;bad8   ; 20 veces 27 milisegundos
	call pausa_veces		;bada
elige_teclas_espera:
	call espera_una_tecla		;badd
	cp (ix-001h)		;bae0   ; que no sea la que se acaba de dar
	jr z,elige_teclas_espera		;bae3
	ld (ix+000h),a		;bae5
	inc ix		;bae8
	ld a,028h		;baea   ; 40 veces 27 milisegundos
	call pausa_veces		;baec   ; una pausa contra los rebotes
	pop hl			;baef
	pop bc			;baf0
	djnz elige_teclas_una		;baf1
	ld hl,0bb09h		;baf3   ; textoBorra
	jp escribe_texto		;baf6   ; textoBorra
espera_una_tecla:
	ld a,04fh		;baf9   ; 80 teclas: diez filas de ocho, con la palanca y el boton del mando
espera_una_tecla_mira:
	push af			;bafb
	call mira_tecla		;bafc
	pop de			;baff
	ld a,d			;bb00
	ret z			;bb01   ; si esta pulsada
	dec a			;bb02
	cp 0ffh		;bb03
	jr nz,espera_una_tecla_mira		;bb05
	jr espera_una_tecla		;bb07

; ----------------------------------------------------------------------
; DATOS textoBorra: Una linea de espacios en la fila 14
;   0xbb09..0xbb27  (30 bytes)
DATA_textoBorra:
	defb 00eh,001h	; bb09
	defb 020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,000h	; bb0b                             .

; ----------------------------------------------------------------------
; DATOS textoPulsa: PULSA UNA TECLA PARA: ARRIBA. Con el mando se le pone un 0
;   delante de ARRIBA (0xBB3F)
;   0xbb27..0xbb46  (31 bytes)
DATA_textoPulsa:
	defb 00eh,001h	; bb27
	defb 050h,055h,04ch,053h,041h,020h,055h,04eh,041h,020h,054h,045h,043h,04ch,041h,020h,050h,041h,052h,041h,03ah,020h,041h,052h,052h,049h,042h,041h,000h	; bb29  PULSA UNA TECLA PARA: ARRIBA.

; ----------------------------------------------------------------------
; DATOS textosTeclas: ABAJO, IZQUIERDA, DERECHA, DISPARO, AGACHARSE, PAUSA y
;   RESET, en la fila 14, columna 23. Detras, un byte suelto
;   0xbb46..0xbb92  (76 bytes)
DATA_textosTeclas:
	defb 00eh,017h	; bb46
	defb 041h,042h,041h,04ah,04fh,020h,000h	; bb48
	defb 00eh,017h	; bb4f
	defb 049h,05ah,051h,055h,049h,045h,052h,044h,041h,000h	; bb51  IZQUIERDA.
	defb 00eh,017h	; bb5b
	defb 044h,045h,052h,045h,043h,048h,041h,020h,020h,000h	; bb5d  DERECHA  .
	defb 00eh,017h	; bb67
	defb 044h,049h,053h,050h,041h,052h,04fh,000h	; bb69  DISPARO.
	defb 00eh,017h	; bb71
	defb 041h,047h,041h,043h,048h,041h,052h,053h,045h,000h	; bb73  AGACHARSE.
	defb 00eh,017h	; bb7d
	defb 050h,041h,055h,053h,041h,020h,020h,020h,020h,000h	; bb7f  PAUSA    .
	defb 00eh,017h	; bb89
	defb 052h,045h,053h,045h,054h,000h,002h	; bb8b

; ----------------------------------------------------------------------
; DATOS teclas: Las ocho teclas (fila x 8 + bit): Q, A, O, P, espacio, GRAPH,
;   H y ESC
;   0xbb92..0xbb9a  (8 bytes)
DATA_teclas:
	defb 026h,016h,024h,025h,040h,032h,01dh,03ah	; bb92  &.$%@2.:

; ----------------------------------------------------------------------
; DATOS teclasMando: Las cuatro direcciones de la palanca, en la decima fila
;   del teclado
;   0xbb9a..0xbb9e  (4 bytes)
DATA_teclasMando:
	defb 04dh,04eh,04ch,04fh	; bb9a

; ======================================================================
; CODIGO 0xbb9e..0xbbab  (13 bytes)
; ======================================================================


pinta_menu:
	ld hl,0bbabh		;bb9e   ; textosMenu
	ld b,008h		;bba1   ; ocho textos: aqui si sale DINAMIC 1989
pinta_menu_texto:
	push bc			;bba3
	call escribe_texto		;bba4
	pop bc			;bba7
	djnz pinta_menu_texto		;bba8
	ret			;bbaa

; ----------------------------------------------------------------------
; DATOS textosMenu: El titulo, las tres opciones, los tres nombres y DINAMIC
;   1989
;   0xbbab..0xbc3b  (144 bytes)
DATA_textosMenu:
	defb 002h,008h	; bbab
	defb 041h,046h,054h,045h,052h,020h,054h,048h,045h,020h,057h,041h,052h,000h	; bbad  AFTER THE WAR.
	defb 006h,00ah	; bbbb
	defb 031h,020h,020h,04ah,055h,047h,041h,052h,000h	; bbbd  1  JUGAR.
	defb 008h,00ah	; bbc6
	defb 032h,020h,020h,054h,045h,043h,04ch,041h,053h,000h	; bbc8  2  TECLAS.
	defb 00ah,00ah	; bbd2
	defb 033h,020h,020h,04ah,04fh,059h,053h,054h,049h,043h,04bh,000h	; bbd4  3  JOYSTICK.
	defb 010h,004h	; bbe0
	defb 050h,052h,04fh,047h,052h,041h,04dh,041h,03ah,020h,045h,04eh,052h,049h,051h,055h,045h,020h,043h,045h,052h,056h,045h,052h,041h	; bbe2  PROGRAMA: ENRIQUE CERVERA
	defb 000h,012h	; bbfb
	defb 004h,056h,045h,052h,053h,049h,04fh,04eh,020h,04dh,053h,058h,03ah,04dh,041h,052h,043h,04fh,053h,020h,04ah,04fh,055h,052h,04fh	; bbfd  .VERSION MSX:MARCOS JOURO
	defb 04eh,000h	; bc16
	defb 014h,008h,047h,052h,041h,046h,049h,043h,04fh,053h,03ah,020h,053h,04eh,041h,054h,043h,048h	; bc18  ..GRAFICOS: SNATCH
	defb 04fh,000h	; bc2a
	defb 016h,00ah,044h,049h,04eh,041h,04dh,049h,043h,020h,031h,039h,038h	; bc2c  ..DINAMIC 198
	defb 039h,000h	; bc39

; ======================================================================
; CODIGO 0xbc3b..0xbcff  (196 bytes)
; ======================================================================


pinta_cargador:
	ld a,09ah		;bc3b   ; la pieza 0x9A, en la linea 128, columna 16
	ld hl,08010h		;bc3d
	jp pinta_pieza_en_pantalla		;bc40
gasta_cargador:
	ld a,(0b950h)		;bc43   ; cargador
	neg		;bc46   ; en positivo
	add a,00dh		;bc48   ; los que faltan de trece
	ret z			;bc4a
	cp 00eh		;bc4b
	ret nc			;bc4d   ; un numero raro: nada
	ld b,a			;bc4e
	ld de,000f9h		;bc4f   ; 249 bytes hasta el caracter de debajo
	ld hl,05080h		;bc52   ; la VRAM de la barra: fila 16, columna 16
gasta_cargador_uno:
	push bc			;bc55
	ld b,003h		;bc56   ; tres lineas por disparo
gasta_cargador_linea:
	ld a,l			;bc58
	di			;bc59
	out (099h),a		;bc5a   ; al VDP: el byte bajo de la direccion, o el valor
	ld a,h			;bc5c
	out (099h),a		;bc5d   ; y el byte alto, o el numero de registro
	xor a			;bc5f
	out (098h),a		;bc60   ; a la VRAM
	ei			;bc62
	ld a,008h		;bc63   ; y el caracter de al lado
	add a,l			;bc65
	di			;bc66
	out (099h),a		;bc67   ; al VDP: el byte bajo de la direccion, o el valor
	ld a,h			;bc69
	out (099h),a		;bc6a   ; y el byte alto, o el numero de registro
	xor a			;bc6c
	out (098h),a		;bc6d   ; a la VRAM
	ei			;bc6f
	ld a,l			;bc70
	and 007h		;bc71   ; en que linea del caracter esta
	cp 007h		;bc73
	jr nz,gasta_cargador_sig		;bc75   ; la ultima linea del caracter
	add hl,de			;bc77
	djnz gasta_cargador_linea		;bc78   ; 3 veces
	pop bc			;bc7a
	djnz gasta_cargador_uno		;bc7b
	ret			;bc7d
gasta_cargador_sig:
	inc hl			;bc7e
	djnz gasta_cargador_linea		;bc7f
	pop bc			;bc81
	djnz gasta_cargador_uno		;bc82
	ret			;bc84

; ----------------------------------------------------------------------
; Un trozo de la primera parte, sin camino de llegada: es el final de su rutina de pintar el marcador (0xBAD5)
; ----------------------------------------------------------------------
resto_BC85:
	call apaga_pantalla		;bc85
	ld hl,042b2h		;bc88   ; marcadorDibujo
	ld de,00d00h		;bc8b
	ld bc,00b00h		;bc8e
	call 0005ch		;bc91   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld de,04150h		;bc94   ; marcadorColores
	ld hl,02d00h		;bc97
	ld bc,00160h		;bc9a
	call pinta_colores		;bc9d
	ret			;bca0

; ----------------------------------------------------------------------
; Cada color, a las ocho lineas de su caracter. DE, los colores, con el formato del Spectrum; HL, la VRAM; BC, cuantos
; ----------------------------------------------------------------------
pinta_colores:
	ld a,0c9h		;bca1   ; un ret detras de poner la direccion: 0xD63E solo la coloca
	ld (0d64bh),a		;bca3   ; escribe dentro de la instruccion de 0xD64B
	ld (0f977h),hl		;bca6   ; a el puntero
	call vpoke		;bca9
	ld a,03ah		;bcac   ; y la instruccion que habia
	ld (0d64bh),a		;bcae   ; escribe dentro de la instruccion de 0xD64B
pinta_color:
	ld a,(de)			;bcb1
	call color_spectrum		;bcb2   ; al del MSX
	ld (0f975h),a		;bcb5   ; a el valor (o la columna)
	push bc			;bcb8
	ld b,008h		;bcb9   ; ocho lineas
pinta_color_linea:
	call vpoke_2		;bcbb
	djnz pinta_color_linea		;bcbe   ; 8 veces
	pop bc			;bcc0
	inc de			;bcc1
	dec bc			;bcc2
	ld a,b			;bcc3
	or c			;bcc4
	jr nz,pinta_color		;bcc5
	ret			;bcc7

; ----------------------------------------------------------------------
; Del byte de color del Spectrum (brillo en el bit 6, fondo en los bits 3 a 5 y tinta en los 0 a 2) al del MSX
; ----------------------------------------------------------------------
color_spectrum:
	push bc			;bcc8
	ld b,a			;bcc9
	rra			;bcca   ; el fondo
	rra			;bccb
	rra			;bccc
	and 007h		;bccd
	inc a			;bccf
	push hl			;bcd0
	ld hl,color_spectrum_fin		;bcd1   ; la tabla, dos bytes por color: normal y con brillo
color_spectrum_fondo:
	inc hl			;bcd4
	inc hl			;bcd5
	dec a			;bcd6
	jp nz,color_spectrum_fondo		;bcd7
	bit 6,b		;bcda   ; con brillo, el segundo
	jp z,color_spectrum_tinta		;bcdc
	inc hl			;bcdf
color_spectrum_tinta:
	ld c,(hl)			;bce0
	ld a,b			;bce1   ; ahora la tinta
	and 007h		;bce2
	inc a			;bce4
	ld hl,color_spectrum_fin		;bce5
color_spectrum_busca:
	inc hl			;bce8
	inc hl			;bce9
	dec a			;bcea
	jp nz,color_spectrum_busca		;bceb
	bit 6,b		;bcee
	jp z,color_spectrum_junta		;bcf0
	inc hl			;bcf3
color_spectrum_junta:
	ld a,(hl)			;bcf4
	rla			;bcf5   ; la tinta, arriba
	rla			;bcf6
	rla			;bcf7
	rla			;bcf8
	and 0f0h		;bcf9
	or c			;bcfb
	pop hl			;bcfc
color_spectrum_fin:
	pop bc			;bcfd
	ret			;bcfe

; ----------------------------------------------------------------------
; DATOS tablaColores: Los ocho colores del Spectrum en el MSX, sin brillo y
;   con el: negro, azul, rojo, magenta, verde, cian, amarillo y blanco
;   0xbcff..0xbd0f  (16 bytes)
DATA_tablaColores:
	defb 001h,001h	; bcff
	defb 004h,004h	; bd01
	defb 006h,008h	; bd03
	defb 00dh,00dh	; bd05
	defb 00ch,002h	; bd07
	defb 007h,007h	; bd09
	defb 00ah,00bh	; bd0b
	defb 00fh,00fh	; bd0d

; ======================================================================
; CODIGO 0xbd0f..0xbd5b  (76 bytes)
; ======================================================================


pinta_marcador:
	call apaga_pantalla		;bd0f   ; con la pantalla apagada
	ld hl,042b2h		;bd12   ; el dibujo del marcador, de la fila 14 a la 23
	ld de,00e00h		;bd15   ; 2.560 bytes
	ld bc,00a00h		;bd18
	call 0005ch		;bd1b   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld de,04150h		;bd1e   ; y sus colores
	ld hl,02e00h		;bd21
	ld bc,00160h		;bd24   ; once filas de 32
	call pinta_colores		;bd27
	call apunta_y_enciende		;bd2a   ; y la vuelve a encender
	ret			;bd2d
guarda_marcador:
	ld hl,00e00h		;bd2e   ; de la VRAM a 0x42B2, para la partida siguiente
	ld de,042b2h		;bd31   ; marcadorDibujo
	ld bc,00b00h		;bd34   ; 2.816 bytes: una fila mas de lo que pinto
	call 00059h		;bd37   ; BIOS LDIRMV - Block transfers to memory from VRAM
	ret			;bd3a

; ----------------------------------------------------------------------
; HL, un texto: fila, columna y letras hasta un 0
; ----------------------------------------------------------------------
escribe_texto:
	ld a,(hl)			;bd3b
	ld (04102h),a		;bd3c   ; a fila del cursor
	inc hl			;bd3f
	ld a,(hl)			;bd40
	ld (04103h),a		;bd41   ; a columna del cursor
	inc hl			;bd44
escribe_texto_letra:
	ld a,(hl)			;bd45
	inc hl			;bd46
	or a			;bd47
	ret z			;bd48
	call escribe_letra		;bd49
	jr escribe_texto_letra		;bd4c
escribe_letra:
	push hl			;bd4e
	push de			;bd4f
	call pinta_letra		;bd50
	pop de			;bd53
	pop hl			;bd54
	ret			;bd55
pinta_cifra:
	add a,030h		;bd56   ; de numero a letra
	jp escribe_letra		;bd58

; ----------------------------------------------------------------------
; DATOS quedaTiempo: Cero: se ha acabado
;   0xbd5b..0xbd5c  (1 bytes)
DATA_quedaTiempo:
	defb 000h	; bd5b

; ----------------------------------------------------------------------
; DATOS vidas: Vidas en la reserva; 0xFF, ninguna ni la que se jugaba
;   0xbd5c..0xbd5d  (1 bytes)
DATA_vidas:
	defb 000h	; bd5c

; ======================================================================
; CODIGO 0xbd5d..0xbe6c  (271 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LAS BALAS DE LOS ENEMIGOS =====
; ----------------------------------------------------------------------
balas:
	ld hl,067c0h		;bd5d   ; ocho fichas de cinco bytes: clase, columna, linea y lo que avanza en cada una
	ld b,008h		;bd60
balas_una:
	push bc			;bd62
	push hl			;bd63
	ld a,(hl)			;bd64
	or a			;bd65
	jr z,balas_libre		;bd66   ; a balas_libre
	inc hl			;bd68
	ld e,(hl)			;bd69   ; columna
	inc hl			;bd6a
	ld d,(hl)			;bd6b   ; linea
	inc hl			;bd6c
	ld c,(hl)			;bd6d   ; lo que avanza en columnas
	inc hl			;bd6e
	ld b,(hl)			;bd6f   ; y en lineas
	add a,028h		;bd70
	call dibuja_figura		;bd72   ; las figuras 41, 42 y 43
	pop hl			;bd75
	push bc			;bd76
	call bala_da		;bd77   ; da al protagonista?
	pop bc			;bd7a
	ld a,e			;bd7b
	add a,c			;bd7c   ; la columna nueva
	cp 040h		;bd7d   ; fuera de la ventana
	jr c,balas_linea		;bd7f
	ld (hl),000h		;bd81   ; sale por un lado: fuera
balas_linea:
	ld e,a			;bd83
	ld a,d			;bd84
	add a,b			;bd85   ; la linea nueva
	cp 068h		;bd86   ; o por debajo del suelo
	jr c,balas_guarda		;bd88
	ld (hl),000h		;bd8a   ; toca el suelo: fuera
balas_guarda:
	ld d,a			;bd8c
	inc hl			;bd8d
	ld (hl),e			;bd8e
	inc hl			;bd8f
	ld (hl),d			;bd90
	jr balas_siguiente		;bd91
balas_libre:
	pop hl			;bd93
	inc hl			;bd94
	inc hl			;bd95
balas_siguiente:
	inc hl			;bd96
	inc hl			;bd97
	inc hl			;bd98
	pop bc			;bd99
	djnz balas_una		;bd9a
	ret			;bd9c
bala_da:
	ld c,007h		;bd9d   ; la cabeza, en la linea 54; ocho mas abajo si se cubre y otras ocho si esta agachado
	ld a,(0b76fh)		;bd9f   ; arma
	cp 006h		;bda2
	jr nz,bala_da_agachado		;bda4   ; si arma no es 6
	inc c			;bda6   ; cubierto
bala_da_agachado:
	ld a,(0b770h)		;bda7   ; piernas
	cp 003h		;bdaa
	jr nz,bala_da_altura		;bdac   ; si piernas no es 3
	inc c			;bdae   ; agachado
bala_da_altura:
	ld a,c			;bdaf
	add a,a			;bdb0   ; 7, 8 o 9, por ocho
	add a,a			;bdb1
	add a,a			;bdb2
	sub 002h		;bdb3   ; pasa por encima
	cp d			;bdb5
	ret nc			;bdb6
	ld a,d			;bdb7
	cp 066h		;bdb8   ; o por debajo
	ret nc			;bdba
	ld a,(0b954h)		;bdbb   ; por detras
	cp e			;bdbe
	ret nc			;bdbf
	add a,006h		;bdc0
	cp e			;bdc2   ; o por delante: mide seis columnas
	ret c			;bdc3
	ld a,005h		;bdc4   ; el choque de la bala
	push hl			;bdc6
	call nueva_explosion		;bdc7   ; una explosion de la clase 5
	pop hl			;bdca
	ld (hl),000h		;bdcb   ; la bala desaparece
	ld a,(0b76fh)		;bdcd   ; arma
	cp 006h		;bdd0
	ret z			;bdd2   ; cubierto, no le hace nada
	ld a,(0b956h)		;bdd3   ; energia
	or a			;bdd6
	ret z			;bdd7   ; si energia es 0
	or a			;bdd8
	dec a			;bdd9   ; una linea menos de energia
	ld (0b956h),a		;bdda   ; a energia
	ret nz			;bddd   ; si energia - 1 no es 0
	jp pierde_vida		;bdde   ; sin energia: una vida

; ----------------------------------------------------------------------
; A, la clase; E, la columna; D, la linea; C y B, lo que avanza en columnas y en lineas
; ----------------------------------------------------------------------
nueva_bala:
	ld hl,067c0h		;bde1   ; balasFichas
	push af			;bde4
	push bc			;bde5
	push de			;bde6
	ld de,00005h		;bde7
	ld b,008h		;bdea
nueva_bala_busca:
	ld a,(hl)			;bdec
	or a			;bded
	jr z,nueva_bala_pon		;bdee
	add hl,de			;bdf0
	djnz nueva_bala_busca		;bdf1   ; 8 veces
	pop de			;bdf3   ; hay ocho: esta no sale
	pop bc			;bdf4
	pop af			;bdf5
	ret			;bdf6
nueva_bala_pon:
	pop de			;bdf7
	pop bc			;bdf8
	pop af			;bdf9
	ld (hl),a			;bdfa   ; clase
	inc hl			;bdfb
	ld (hl),e			;bdfc   ; columna
	inc hl			;bdfd
	ld (hl),d			;bdfe   ; linea
	inc hl			;bdff
	ld (hl),c			;be00   ; avance en columnas
	inc hl			;be01
	ld (hl),b			;be02   ; y en lineas
	ret			;be03

; ----------------------------------------------------------------------
; ===== LAS EXPLOSIONES =====
; ----------------------------------------------------------------------
explosiones:
	ld hl,0678eh		;be04   ; dieciseis fichas de tres bytes: figura, columna y linea
	ld b,010h		;be07   ; dieciseis
explosiones_una:
	push bc			;be09
	push hl			;be0a
	ld a,(hl)			;be0b
	or a			;be0c
	jr z,explosiones_guarda		;be0d   ; a explosiones_guarda
	inc hl			;be0f
	ld e,(hl)			;be10   ; columna
	inc hl			;be11
	ld d,(hl)			;be12   ; linea
	push af			;be13
	call dibuja_figura		;be14
	pop af			;be17
	and 07fh		;be18   ; la figura siguiente
	inc a			;be1a
	cp 030h		;be1b   ; las que van detras de la ultima de cada clase
	jr z,explosiones_acaba		;be1d   ; 47 era la ultima de la llamarada
	cp 034h		;be1f
	jr z,explosiones_acaba		;be21   ; 51, la del estallido en diagonal
	cp 037h		;be23
	jr z,explosiones_acaba		;be25   ; 54, la del fogonazo del soldado
	cp 03ah		;be27
	jr z,explosiones_acaba		;be29   ; 57, la del otro fogonazo
	cp 04dh		;be2b
	jr z,explosiones_acaba		;be2d   ; 76, la de la bola blanca
	cp 056h		;be2f
	jr nz,explosiones_guarda		;be31   ; 85, la de la chispa
explosiones_acaba:
	xor a			;be33
	pop hl			;be34
	ld (hl),a			;be35
	push hl			;be36
explosiones_guarda:
	pop hl			;be37
	xor (hl)			;be38   ; conserva el bit 7, el espejo
	and 07fh		;be39
	xor (hl)			;be3b
	ld (hl),a			;be3c
	inc hl			;be3d
	inc hl			;be3e
	inc hl			;be3f
	pop bc			;be40
	djnz explosiones_una		;be41
	ret			;be43

; ----------------------------------------------------------------------
; A, la clase (bit 7, vista en el espejo); E, la columna; D, la linea
; ----------------------------------------------------------------------
nueva_explosion:
	ld hl,0be6ch		;be44   ; explosionesClases
	push af			;be47
	and 07fh		;be48
	call suma_a_hl		;be4a   ; el dato que toca de explosionesClases
	ld c,(hl)			;be4d   ; su primera figura
	pop af			;be4e
	and 080h		;be4f
	or c			;be51   ; y el lado
	ld c,a			;be52
	ld hl,0678eh		;be53   ; explosionesFichas
	ld b,010h		;be56
nueva_explosion_busca:
	ld a,(hl)			;be58
	or a			;be59
	jr z,nueva_explosion_pon		;be5a
	inc hl			;be5c
	inc hl			;be5d
	inc hl			;be5e
	djnz nueva_explosion_busca		;be5f   ; 16 veces
	ret			;be61   ; hay dieciseis: esta no sale
nueva_explosion_pon:
	ld (hl),c			;be62   ; figura
	inc hl			;be63
	ld (hl),e			;be64   ; columna
	inc hl			;be65
	ld (hl),d			;be66   ; linea
	xor a			;be67   ; el sonido 0, la explosion
	call toca_sonido		;be68
	ret			;be6b

; ----------------------------------------------------------------------
; DATOS explosionesClases: La primera figura de las seis clases: llamarada,
;   estallido en diagonal, fogonazo del soldado, fogonazo, bola blanca y
;   chispa
;   0xbe6c..0xbe72  (6 bytes)
DATA_explosionesClases:
	defb 02ch,030h,034h,037h,04ah,052h	; be6c

; ======================================================================
; CODIGO 0xbe72..0xbe8e  (28 bytes)
; ======================================================================


varias_explosiones:
	ld b,(hl)			;be72   ; cuantas, y de cada una columna, linea y clase
	inc hl			;be73
varias_explosiones_una:
	push bc			;be74
	push de			;be75
	ld a,(hl)			;be76
	add a,e			;be77   ; columna, contada desde la de quien estalla
	ld e,a			;be78
	inc hl			;be79
	ld a,(hl)			;be7a   ; y linea
	add a,d			;be7b
	ld d,a			;be7c
	inc hl			;be7d
	ld a,(hl)			;be7e
	inc hl			;be7f
	push hl			;be80
	call nueva_explosion		;be81
	pop hl			;be84
	pop de			;be85
	pop bc			;be86
	djnz varias_explosiones_una		;be87
	xor a			;be89
	call toca_sonido		;be8a
	ret			;be8d

; ----------------------------------------------------------------------
; DATOS misilVuelo: Vueltas que le quedan de vuelo; de 0x80 a 0x87, cayendo;
;   0xFF, no hay
;   0xbe8e..0xbe8f  (1 bytes)
DATA_misilVuelo:
	defb 000h	; be8e

; ----------------------------------------------------------------------
; DATOS misilSitio: Columna y linea
;   0xbe8f..0xbe91  (2 bytes)
DATA_misilSitio:
	defb 000h,000h	; be8f

; ----------------------------------------------------------------------
; DATOS misilSitio2: Las de la otra mitad cuando se parte
;   0xbe91..0xbe93  (2 bytes)
DATA_misilSitio2:
	defb 000h,000h	; be91

; ----------------------------------------------------------------------
; DATOS misilCae: Lo que baja por vuelta la mitad que cae
;   0xbe93..0xbe94  (1 bytes)
DATA_misilCae:
	defb 000h	; be93

; ======================================================================
; CODIGO 0xbe94..0xbf20  (140 bytes)
; ======================================================================


quita_enemigo:
	xor a			;be94   ; su ficha y su blanco, libres
	ld (ix+000h),a		;be95   ; a tipo
	call su_blanco		;be98
	ld (hl),a			;be9b
	ret			;be9c
su_blanco:
	ld l,(ix+009h)		;be9d   ; su blanco
	ld h,(ix+00ah)		;bea0   ; su blanco, el byte alto
	ret			;bea3
su_sitio:
	ld e,(ix+007h)		;bea4   ; su columna en la ventana
	ld d,(ix+008h)		;bea7   ; su altura
	ret			;beaa
su_columna:
	ld e,(ix+005h)		;beab   ; su columna
	ld d,(ix+006h)		;beae   ; su columna, el byte alto
	ret			;beb1
pone_ventana:
	call columna_en_ventana		;beb2   ; y devuelve su altura en D
	ld (ix+007h),e		;beb5   ; a su columna en la ventana
	ld d,(ix+008h)		;beb8   ; su altura
	ret			;bebb

; ----------------------------------------------------------------------
; ===== LOS ENEMIGOS =====
; Hay sitio para cuatro a la vez, en fichas de 16 bytes (0x672A): tipo, cuatro datos de la lista, columna del recorrido, columna de la ventana,
; altura, sitio de su blanco... La cuarta ficha es para los tipos 1 y 2, los grandes. La lista (0xBF2C) dice en que columna entra cada uno.
; ----------------------------------------------------------------------
enemigos:
	ld hl,(0bf20h)		;bebc   ; el siguiente de la lista
	ld e,(hl)			;bebf
	inc hl			;bec0
	ld d,(hl)			;bec1
	inc hl			;bec2
	push hl			;bec3
	ld hl,(0ce93h)		;bec4   ; columnaRecorrido
	call compara_hl_de		;bec7   ; le toca en esta columna?
	pop hl			;beca
	jr nz,mueve_enemigos		;becb   ; a mueve_enemigos
	push hl			;becd
	ld a,(hl)			;bece
	cp 003h		;becf   ; el robot y el zancudo tienen su propia ficha
	ld hl,0675ah		;bed1
	jr c,enemigo_nuevo		;bed4
	ld hl,0672ah		;bed6   ; los demas buscan una libre
	ld de,00010h		;bed9
	ld b,003h		;bedc
enemigos_libre:
	ld a,(hl)			;bede
	or a			;bedf
	jr z,enemigo_nuevo		;bee0
	add hl,de			;bee2
	djnz enemigos_libre		;bee3   ; 3 veces
	pop hl			;bee5   ; no la hay: este enemigo no sale, y se pasa al siguiente
	ld de,00005h		;bee6
	add hl,de			;bee9
	ld (0bf20h),hl		;beea   ; a pSalidas
	jr enemigos		;beed   ; a enemigos
enemigo_nuevo:
	pop de			;beef
	ex de,hl			;bef0
	ld bc,00005h		;bef1
	ldir		;bef4   ; copia sus cinco bytes
	ld (0bf20h),hl		;bef6   ; a pSalidas
	jr enemigos		;bef9   ; y puede que en la misma columna entre otro
mueve_enemigos:
	ld hl,0672ah		;befb   ; fichas
	ld de,00010h		;befe
	ld b,004h		;bf01
mueve_enemigo:
	push bc			;bf03
	push de			;bf04
	push hl			;bf05
	ld a,(hl)			;bf06
	or a			;bf07   ; ficha libre
	jr z,enemigo_siguiente		;bf08
	res 7,a		;bf0a   ; quita el bit de puesto en marcha
	dec a			;bf0c
	add a,a			;bf0d
	ld hl,0bf22h		;bf0e   ; rutinasEnemigos
	call suma_a_hl		;bf11   ; el dato que toca de rutinasEnemigos
	ld a,(hl)			;bf14   ; HL = la palabra que hay ahi
	inc hl			;bf15
	ld h,(hl)			;bf16
	ld l,a			;bf17   ; a la rutina de su tipo, que acaba en 0xBF19
	jp (hl)			;bf18
enemigo_siguiente:
	pop hl			;bf19
enemigo_siguiente_2:
	pop de			;bf1a
	pop bc			;bf1b
	add hl,de			;bf1c
	djnz mueve_enemigo		;bf1d
	ret			;bf1f

; ----------------------------------------------------------------------
; DATOS pSalidas: El siguiente enemigo de la lista
;   0xbf20..0xbf22  (2 bytes)
DATA_pSalidas:
	defb 000h,000h	; bf20

; ----------------------------------------------------------------------
; DATOS rutinasEnemigos: Una rutina por tipo: 1, el robot; 2, el zancudo; 3,
;   el soldado; 4, la torreta; 5, el platillo
;   0xbf22..0xbf2c  (10 bytes)
DATA_rutinasEnemigos:
	defw 0c220h,0c6fdh,0c84dh,0c149h,0ca49h	; bf22

; ----------------------------------------------------------------------
; DATOS salidasFase1: Los enemigos de la fase 1: columna, tipo y cuatro datos
;   (lo que aguanta, donde entra, cada cuanto dispara y lo que avanza)
;   0xbf2c..0xbfc6  (154 bytes)
DATA_salidasFase1:
	defb 050h,000h,004h,004h,0fch,014h,000h	; bf2c
	defb 055h,000h,005h,004h,0bch,019h,080h	; bf33
	defb 05fh,000h,005h,004h,0bch,019h,080h	; bf3a
	defb 06eh,000h,005h,005h,0ffh,013h,000h	; bf41
	defb 073h,000h,004h,005h,0fch,010h,000h	; bf48
	defb 07dh,000h,005h,004h,0ffh,019h,000h	; bf4f
	defb 082h,000h,005h,004h,0ffh,019h,000h	; bf56
	defb 091h,000h,004h,004h,0fah,01eh,000h	; bf5d
	defb 0a0h,000h,005h,004h,0ffh,019h,000h	; bf64
	defb 0a5h,000h,005h,005h,0bch,00fh,080h	; bf6b
	defb 0afh,000h,005h,005h,0bch,00fh,080h	; bf72
	defb 0b4h,000h,004h,005h,0dch,014h,080h	; bf79
	defb 0c3h,000h,005h,005h,0ffh,013h,000h	; bf80
	defb 0c8h,000h,005h,005h,0ffh,013h,000h	; bf87
	defb 0d2h,000h,005h,005h,0ffh,019h,000h	; bf8e
	defb 0d7h,000h,004h,004h,0fah,018h,000h	; bf95
	defb 0e1h,000h,004h,004h,0fah,018h,000h	; bf9c
	defb 0f0h,000h,005h,005h,0ffh,013h,000h	; bfa3
	defb 0f4h,000h,005h,005h,0bch,00fh,080h	; bfaa
	defb 000h,001h,005h,005h,0bch,00fh,080h	; bfb1
	defb 004h,001h,005h,005h,0ffh,013h,000h	; bfb8
	defb 034h,001h,001h,000h,000h,040h,000h	; bfbf

; ----------------------------------------------------------------------
; DATOS salidasFase2: Los de la fase 2
;   0xbfc6..0xc08a  (196 bytes)
DATA_salidasFase2:
	defb 086h,001h,003h,006h,0ffh,00ah,0ffh	; bfc6
	defb 088h,001h,003h,004h,0bch,00eh,002h	; bfcd
	defb 090h,001h,003h,005h,0ffh,00ah,0ffh	; bfd4
	defb 094h,001h,005h,005h,0ffh,019h,000h	; bfdb
	defb 098h,001h,004h,005h,0fah,018h,000h	; bfe2
	defb 09fh,001h,003h,004h,0ffh,00ah,0ffh	; bfe9
	defb 0a4h,001h,003h,004h,0ffh,00ah,0ffh	; bff0
	defb 0a8h,001h,003h,004h,0bch,00ah,002h	; bff7
	defb 0aeh,001h,005h,005h,0ffh,019h,000h	; bffe
	defb 0b4h,001h,005h,006h,0ffh,014h,000h	; c005
	defb 0b8h,001h,003h,004h,0ffh,00ah,0ffh	; c00c
	defb 0c2h,001h,004h,005h,0f8h,00fh,000h	; c013
	defb 0c8h,001h,003h,005h,0bch,00ah,002h	; c01a
	defb 0cch,001h,003h,005h,0bch,00ah,002h	; c021
	defb 0dbh,001h,005h,005h,0bch,00ah,080h	; c028
	defb 0eah,001h,005h,005h,0bch,019h,080h	; c02f
	defb 0f4h,001h,003h,005h,0bch,008h,002h	; c036
	defb 004h,002h,005h,006h,0ffh,019h,000h	; c03d
	defb 008h,002h,003h,005h,0bch,00ah,002h	; c044
	defb 00ch,002h,003h,005h,0ffh,00ah,0ffh	; c04b
	defb 021h,002h,005h,006h,0ffh,019h,000h	; c052
	defb 038h,002h,005h,006h,0ffh,019h,000h	; c059
	defb 03ah,002h,004h,005h,0dah,014h,080h	; c060
	defb 044h,002h,003h,006h,0bch,008h,002h	; c067
	defb 046h,002h,003h,006h,0ffh,008h,0ffh	; c06e
	defb 054h,002h,005h,006h,0ffh,013h,000h	; c075
	defb 05ch,002h,003h,006h,0ffh,008h,0ffh	; c07c
	defb 074h,002h,001h,003h,001h,020h,000h	; c083

; ----------------------------------------------------------------------
; DATOS salidasFase3: Los de la fase 3
;   0xc08a..0xc149  (191 bytes)
DATA_salidasFase3:
	defb 0c4h,002h,002h,00bh,00ch,000h,000h	; c08a
	defb 0c6h,002h,003h,00ah,0bch,008h,002h	; c091
	defb 0d0h,002h,005h,008h,0ffh,00fh,000h	; c098
	defb 0d4h,002h,003h,007h,0bch,008h,002h	; c09f
	defb 0e4h,002h,004h,008h,0d8h,014h,080h	; c0a6
	defb 0eeh,002h,002h,00bh,00ah,000h,000h	; c0ad
	defb 0f0h,002h,003h,007h,0ffh,008h,0ffh	; c0b4
	defb 0f8h,002h,005h,008h,0bch,014h,080h	; c0bb
	defb 002h,003h,003h,007h,0bch,008h,002h	; c0c2
	defb 006h,003h,003h,006h,0ffh,006h,0ffh	; c0c9
	defb 00ch,003h,004h,006h,0d0h,00ch,080h	; c0d0
	defb 020h,003h,005h,008h,0bch,014h,080h	; c0d7
	defb 026h,003h,002h,00bh,00bh,000h,000h	; c0de
	defb 03eh,003h,003h,006h,0ffh,006h,0ffh	; c0e5
	defb 042h,003h,003h,006h,0bch,008h,002h	; c0ec
	defb 04ch,003h,005h,008h,0bch,012h,080h	; c0f3
	defb 04eh,003h,002h,00bh,00bh,000h,000h	; c0fa
	defb 052h,003h,004h,006h,0fch,005h,000h	; c101
	defb 058h,003h,004h,006h,0d0h,005h,080h	; c108
	defb 060h,003h,003h,00ah,0ffh,006h,0ffh	; c10f
	defb 066h,003h,002h,00bh,00eh,000h,000h	; c116
	defb 070h,003h,003h,00ah,0ffh,006h,0ffh	; c11d
	defb 07ah,003h,005h,00ah,0bch,008h,080h	; c124
	defb 080h,003h,002h,00bh,00ah,000h,000h	; c12b
	defb 094h,003h,003h,006h,0ffh,006h,0ffh	; c132
	defb 098h,003h,003h,006h,0ffh,004h,0ffh	; c139
	defb 0b4h,003h,001h,003h,002h,040h,000h	; c140
	defb 0ffh,0ffh	; c147

; ======================================================================
; CODIGO 0xc149..0xc315  (460 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ----- La torreta: cuelga de un brazo que baja del techo -----
; ----------------------------------------------------------------------
torreta:
	pop hl			;c149
	push hl			;c14a
	bit 7,(hl)		;c14b
	jr nz,torreta_piensa		;c14d
	call pon_en_marcha		;c14f   ; columna, blanco y primer disparo
	ld (ix+00dh),001h		;c152   ; a su paso o su figura
	ld (ix+007h),000h		;c156   ; empieza arriba del todo
	ld (ix+008h),000h		;c15a   ; a su altura
	jr torreta		;c15e
torreta_piensa:
	push hl			;c160
	pop ix		;c161
	call su_blanco		;c163
	ld a,(hl)			;c166
	or a			;c167   ; le quedan golpes?
	jr nz,torreta_viva		;c168
	ld hl,0ca11h		;c16a   ; explosionesTorreta
	call su_sitio		;c16d   ; las cuatro explosiones, donde estaba
	res 7,d		;c170   ; sin el signo que marca que sube
	call varias_explosiones		;c172
torreta_fin:
	call quita_enemigo		;c175
	ld de,001a7h		;c178   ; 4.230 puntos
	call suma_puntos		;c17b   ; 4230 puntos
	jp enemigo_siguiente		;c17e
torreta_viva:
	ld hl,(0ce93h)		;c181   ; columnaRecorrido
	call su_columna		;c184
	and a			;c187   ; sin acarreo, para restar
	sbc hl,de		;c188
	ld a,l			;c18a
	cp 044h		;c18b   ; se ha salido por la izquierda; tambien suma los puntos
	jr nc,torreta_fin		;c18d
	ld hl,(0b951h)		;c18f   ; columnaProta
	xor a			;c192
	sbc hl,de		;c193
	jr c,torreta_apunta		;c195   ; el protagonista esta a la derecha
	ld a,080h		;c197
torreta_apunta:
	ld (ix+00ch),a		;c199   ; a hacia donde mira
	ld c,003h		;c19c   ; cuatro inclinaciones, segun lo lejos que este
	ld a,l			;c19e
	add a,008h		;c19f   ; a ocho columnas o menos
	cp 010h		;c1a1
	jr c,torreta_altura		;c1a3
	dec c			;c1a5
	add a,008h		;c1a6
	cp 020h		;c1a8
	jr c,torreta_altura		;c1aa
	dec c			;c1ac
torreta_altura:
	ld (ix+00dh),c		;c1ad   ; a su paso o su figura
	ld a,(ix+008h)		;c1b0   ; su altura
	cp 020h		;c1b3
	jr z,torreta_cambia		;c1b5   ; si su altura es 32
	cp 010h		;c1b7   ; parada a 32 lineas, o a 16
	jr z,torreta_cambia		;c1b9   ; si su altura es 16
	ld c,002h		;c1bb   ; baja
	bit 7,(ix+008h)		;c1bd   ; su altura
	jr z,torreta_mueve		;c1c1   ; si el bit 7 de su altura es 0
	ld c,0feh		;c1c3   ; subiendo
torreta_mueve:
	add a,c			;c1c5   ; dos lineas por vuelta
	ld (ix+008h),a		;c1c6   ; a su altura
torreta_cambia:
	ld a,r		;c1c9
	rrca			;c1cb
	and 003h		;c1cc
	jr nz,torreta_dispara		;c1ce   ; una de cada cuatro vueltas, cambia de altura
	ld a,(ix+008h)		;c1d0   ; su altura
	and 07fh		;c1d3
	cp 020h		;c1d5   ; parada a 32: sube
	ld c,09eh		;c1d7   ; con el bit 7: subiendo desde 30
	jr z,torreta_cambia_pon		;c1d9
	ld c,012h		;c1db   ; si no, sigue bajando desde 18
torreta_cambia_pon:
	ld (ix+008h),a		;c1dd   ; a su altura
torreta_dispara:
	dec (ix+00eh)		;c1e0   ; lo que falta para el disparo
	jr nz,torreta_pinta		;c1e3   ; si lo que falta para el disparo no es 0
	ld b,(ix+00ch)		;c1e5   ; le toca
	ld a,(ix+00dh)		;c1e8   ; su paso o su figura
	call dispara_canion		;c1eb
	ld a,(ix+003h)		;c1ee   ; cada cuanto dispara
	ld (ix+00eh),a		;c1f1   ; a lo que falta para el disparo
torreta_pinta:
	call su_columna		;c1f4
	call pone_ventana		;c1f7
	res 7,d		;c1fa
	ld a,01fh		;c1fc   ; el brazo
	call dibuja_figura		;c1fe   ; la figura 31
	ld a,(ix+00dh)		;c201   ; su paso o su figura
	add a,020h		;c204   ; y la cabeza, figuras 32 a 35
	or (ix+00ch)		;c206   ; hacia donde mira
	call dibuja_figura		;c209   ; 32 mas su inclinacion
	call su_blanco		;c20c
	inc hl			;c20f   ; su blanco: seis columnas por dieciseis lineas
	ld (hl),e			;c210   ; columna de la izquierda
	inc hl			;c211
	ld (hl),d			;c212   ; linea de arriba
	inc hl			;c213
	ld a,e			;c214
	add a,006h		;c215
	ld (hl),a			;c217   ; columna de la derecha
	inc hl			;c218
	ld a,d			;c219
	add a,010h		;c21a
	ld (hl),a			;c21c   ; y linea de abajo
	jp enemigo_siguiente		;c21d

; ----------------------------------------------------------------------
; ----- El robot del final de cada fase. Cada parte es un blanco: el lanzamisiles, el piloto y el costado; el cuerpo no se rompe -----
; ----------------------------------------------------------------------
robot:
	pop hl			;c220
	push hl			;c221
	bit 7,(hl)		;c222
	jr nz,robot_piensa		;c224   ; a robot_piensa
	set 7,(hl)		;c226
	push hl			;c228
	pop ix		;c229
	ld a,001h		;c22b
	ld (0cd4fh),a		;c22d   ; a hayRobot
	ld hl,(0ce93h)		;c230   ; hay robot: el decorado se parara
	dec hl			;c233   ; una columna antes de la que entra
	ld (0c684h),hl		;c234   ; a robotColumna
	ex de,hl			;c237
	call columna_en_ventana		;c238
	ld (0c686h),a		;c23b   ; a robotVentana
	ld a,(ix+002h)		;c23e   ; en su dato 2, cual de los tres es
	add a,a			;c241
	add a,a			;c242   ; por cuatro
	ld hl,0c6b9h		;c243   ; robotTiemposDatos
	call suma_a_hl		;c246   ; el dato que toca de robotTiemposDatos
	push hl			;c249
	ld de,0c690h		;c24a   ; sus cuatro tiempos, y otros cuatro para ir contando
	ld bc,00004h		;c24d
	push bc			;c250
	ldir		;c251
	ld de,0c694h		;c253   ; robotCuentas
	pop bc			;c256
	pop hl			;c257
	ldir		;c258
	ld a,0ffh		;c25a   ; el cuerpo aguanta sin fin
	ld (067f7h),a		;c25c   ; el cuerpo
	ld (0c689h),a		;c25f   ; a robotPostura
	xor a			;c262
	ld (0c688h),a		;c263   ; a robotPaso
	ld (0c68ch),a		;c266   ; a robotRevienta
	bit 1,(ix+001h)		;c269   ; bit 1: lleva piloto
	jr z,robot_costado		;c26d   ; si el bit 1 de lo que aguanta es 0
	ld a,018h		;c26f   ; asoma por detras del cuerpo, desde 24 lineas mas abajo
	ld (0c68bh),a		;c271   ; a pilotoSube
	ld a,(ix+003h)		;c274   ; cada cuanto dispara
	ld (067edh),a		;c277   ; el piloto
robot_costado:
	bit 0,(ix+001h)		;c27a   ; bit 0: lleva la plancha del costado
	jr z,robot_lanzamisiles		;c27e   ; si el bit 0 de lo que aguanta es 0
	xor a			;c280
	ld (0c68dh),a		;c281   ; a costadoGolpe
	ld a,(ix+003h)		;c284   ; cada cuanto dispara
	ld (0c68eh),a		;c287   ; a costadoAntes
	ld (067f2h),a		;c28a   ; la plancha
robot_lanzamisiles:
	xor a			;c28d
	ld (0c68fh),a		;c28e   ; a compuerta
	ld a,(ix+003h)		;c291   ; los tres aguantan lo mismo
	ld (067e8h),a		;c294   ; el lanzamisiles
	jp robot		;c297
robot_piensa:
	push hl			;c29a
	pop ix		;c29b
	ld hl,(0c684h)		;c29d   ; robotColumna
	ld de,(0b951h)		;c2a0   ; columnaProta
	and a			;c2a4   ; sin acarreo, para restar
	sbc hl,de		;c2a5
	ld a,l			;c2a7
	cp 005h		;c2a8   ; a menos de cinco columnas, mata
	jr nc,robot_estado		;c2aa   ; si robotColumna - columnaProta >= 5
	call pierde_vida		;c2ac
robot_estado:
	ld a,(0c68ch)		;c2af   ; robotRevienta
	bit 7,a		;c2b2   ; bit 7: se esta deshaciendo
	jr z,$+102		;c2b4   ; si el bit 7 de robotRevienta es 0: a robot_anda
	dec a			;c2b6   ; un paso mas
	ld (0c68ch),a		;c2b7   ; a robotRevienta
	ld a,(0c688h)		;c2ba   ; robotPaso
	and 003h		;c2bd
	jr z,robot_revienta		;c2bf
	dec a			;c2c1   ; primero se baja del todo
	ld (0c688h),a		;c2c2   ; a robotPaso
	jp robot_altura		;c2c5
robot_revienta:
	ld a,(0c68ch)		;c2c8   ; robotRevienta
	cp 0fbh		;c2cb   ; a la quinta vuelta, las explosiones de abajo
	jr nz,robot_revienta_2		;c2cd   ; si robotRevienta no es 251
	ld de,(0c686h)		;c2cf   ; robotVentana
	ld a,d			;c2d3   ; dieciseis lineas mas arriba
	sub 010h		;c2d4
	ld d,a			;c2d6
	ld hl,0c6f0h		;c2d7   ; explosionesAbajo
	call varias_explosiones		;c2da   ; explosionesAbajo
	jp robot_altura		;c2dd
robot_revienta_2:
	cp 0fbh		;c2e0
	jp nc,robot_altura		;c2e2
	cp 0f6h		;c2e5   ; a la decima
	jr nz,robot_se_hunde		;c2e7
	push af			;c2e9
	ld de,(0c686h)		;c2ea   ; robotVentana
	ld hl,0c6e3h		;c2ee   ; las de arriba
	call varias_explosiones		;c2f1   ; explosionesArriba
	xor a			;c2f4   ; fuera
	ld (067f7h),a		;c2f5   ; el cuerpo deja de ser un blanco
	ld (ix+000h),a		;c2f8   ; a tipo
	ld de,01f40h		;c2fb   ; 80.000 puntos
	call suma_puntos		;c2fe   ; 80000 puntos
	pop af			;c301
robot_se_hunde:
	neg		;c302   ; en positivo: de 6 a 10 y mas
	sub 006h		;c304   ; de la sexta en adelante, cada vez mas abajo
	ld hl,0c315h		;c306   ; hundido
	call suma_a_hl		;c309   ; el dato que toca de hundido
	ld a,(hl)			;c30c
	ld (0c687h),a		;c30d   ; a robotAltura
	xor a			;c310
	push af			;c311   ; en la pila, como si no tuviera postura de patas
	jp robot_pinta		;c312

; ----------------------------------------------------------------------
; DATOS hundido: La linea del cuerpo en cada una de las cinco ultimas vueltas
;   0xc315..0xc31a  (5 bytes)
DATA_hundido:
	defb 022h,024h,026h,02ah,030h	; c315

; ======================================================================
; CODIGO 0xc31a..0xc5b4  (666 bytes)
; ======================================================================


robot_anda:
	ld a,(0cd50h)		;c31a   ; decoradoParado
	or a			;c31d
	jp z,robot_postura		;c31e   ; aun no ha empezado la pelea
	bit 0,(ix+001h)		;c321   ; sin la plancha del costado ya no anda
	jr nz,robot_anda_ciclo		;c325   ; si el bit 0 de lo que aguanta es 1
	ld a,0ffh		;c327
	ld (0c689h),a		;c329   ; a robotPostura
	jr robot_sube_o_baja		;c32c
robot_anda_ciclo:
	ld a,(0c689h)		;c32e   ; robotPostura
	cp 011h		;c331   ; una vuelta de andar son diecisiete posturas
	jr nc,robot_sube_o_baja		;c333   ; si robotPostura >= 17
	inc a			;c335   ; la postura siguiente
	ld (0c689h),a		;c336   ; a robotPostura
	jp robot_postura		;c339

; ----------------------------------------------------------------------
; Los bits 0 y 1 son lo levantado que esta, de 0 a 2; el bit 7, subiendo; el 6, bajando
; ----------------------------------------------------------------------
robot_sube_o_baja:
	ld a,(0c688h)		;c33c   ; robotPaso
	bit 7,a		;c33f
	jr z,robot_baja		;c341   ; si el bit 7 de robotPaso es 0
	and 003h		;c343
	inc a			;c345   ; un paso mas arriba
	cp 002h		;c346
	ld c,a			;c348
	ld a,(0c688h)		;c349   ; robotPaso
	jr nz,robot_sube_pon		;c34c
	res 7,a		;c34e   ; y ha llegado
robot_sube_pon:
	and 0c0h		;c350
	or c			;c352
	ld (0c688h),a		;c353   ; a robotPaso
	jr robot_postura		;c356   ; a robot_postura
robot_baja:
	bit 6,a		;c358
	jr z,robot_espera		;c35a
	and 003h		;c35c
	dec a			;c35e   ; un paso mas abajo
	ld c,a			;c35f
	ld a,(0c688h)		;c360   ; robotPaso
	jr nz,robot_baja_pon		;c363
	res 6,a		;c365   ; y ha llegado
robot_baja_pon:
	jr robot_sube_pon		;c367
robot_espera:
	ld a,(0c694h)		;c369   ; robotCuentas
	or a			;c36c
	jr z,robot_a_andar		;c36d
	dec a			;c36f   ; cuenta hasta la siguiente vuelta de andar; con 0x80 o mas, no llega nunca
	bit 7,a		;c370
	jr z,robot_espera_pon		;c372
	inc a			;c374
robot_espera_pon:
	ld (0c694h),a		;c375   ; a robotCuentas
	jr robot_barra		;c378
robot_a_andar:
	ld a,(0c688h)		;c37a   ; robotPaso
	and 003h		;c37d
	cp 002h		;c37f   ; para andar tiene que estar levantado
	jr z,robot_a_andar_ya		;c381
	or 080h		;c383   ; si no, sube
	ld (0c688h),a		;c385   ; a robotPaso
	jr robot_postura		;c388   ; a robot_postura
robot_a_andar_ya:
	ld a,(0c690h)		;c38a   ; robotTiempos
	ld (0c694h),a		;c38d   ; a robotCuentas
	xor a			;c390
	ld (0c689h),a		;c391   ; desde la primera postura
	jr robot_postura		;c394   ; a robot_postura
robot_barra:
	bit 1,(ix+001h)		;c396   ; sin piloto, la barra es la del lanzamisiles y nunca se levanta
	jr nz,robot_otra_cuenta		;c39a   ; si el bit 1 de lo que aguanta es 1
	ld a,0ffh		;c39c   ; ahora no se mueve
	ld (0c695h),a		;c39e
	ld a,(067e8h)		;c3a1   ; la mitad de lo que aguanta
	srl a		;c3a4
	call barra_enemigo		;c3a6
robot_otra_cuenta:
	ld a,(0c695h)		;c3a9
	or a			;c3ac
	jr z,robot_cambia		;c3ad
	dec a			;c3af
	ld (0c695h),a		;c3b0
	jr robot_postura		;c3b3
robot_cambia:
	ld a,(0c688h)		;c3b5   ; robotPaso
	and 03fh		;c3b8
	or a			;c3ba   ; bajado, a subir; levantado, a bajar
	ld c,080h		;c3bb
	jr z,robot_cambia_pon		;c3bd
	rrc c		;c3bf
robot_cambia_pon:
	or c			;c3c1
	ld (0c688h),a		;c3c2   ; a robotPaso
	ld a,(0c691h)		;c3c5
	ld (0c695h),a		;c3c8
	jr robot_postura		;c3cb
robot_postura:
	ld a,(0c689h)		;c3cd   ; robotPostura
	cp 011h		;c3d0   ; sin andar
	jr nc,robot_altura		;c3d2   ; si robotPostura >= 17
	ld hl,0c698h		;c3d4   ; la figura de las patas en esa postura
	call suma_a_hl		;c3d7   ; el dato que toca de posturas
	ld a,(hl)			;c3da
	cp 005h		;c3db   ; en las posturas 5 y 11 avanza dos columnas
	call z,robot_dos_columnas		;c3dd
	cp 00bh		;c3e0
	call z,robot_dos_columnas		;c3e2
	call bote		;c3e5   ; el cuerpo sube y baja al andar
	push af			;c3e8
	ld a,012h		;c3e9
	add a,c			;c3eb
	ld (0c687h),a		;c3ec   ; a robotAltura
	jr robot_pinta		;c3ef
robot_dos_columnas:
	ld hl,(0c684h)		;c3f1   ; robotColumna
	dec hl			;c3f4   ; dos columnas hacia la izquierda
	dec hl			;c3f5
	ld (0c684h),hl		;c3f6   ; a robotColumna
	ret			;c3f9
robot_altura:
	ld a,(0c688h)		;c3fa   ; robotPaso
	and 003h		;c3fd
	push af			;c3ff
	add a,a			;c400   ; ocho lineas mas arriba por cada paso que ha subido
	add a,a			;c401   ; por ocho
	add a,a			;c402
	add a,040h		;c403   ; la linea 34 menos ocho por paso
	neg		;c405
	add a,062h		;c407
	ld (0c687h),a		;c409   ; a robotAltura
robot_pinta:
	ld de,(0c684h)		;c40c   ; robotColumna
	call columna_en_ventana		;c410   ; donde cae en la ventana robotColumna
	ld a,e			;c413
	ld (0c686h),a		;c414   ; a robotVentana
	ld a,(0cd50h)		;c417   ; decoradoParado
	or a			;c41a   ; en la pelea, el piloto
	call nz,piloto		;c41b   ; si decoradoParado no es 0
	ld de,(0c686h)		;c41e   ; el cuerpo, la figura 11
	ld a,00bh		;c422   ; la figura 11
	call dibuja_figura		;c424   ; la figura 11
	ld a,(0c68ch)		;c427   ; robotRevienta
	sub 003h		;c42a   ; reventando ya no tiene patas
	cp 0f7h		;c42c   ; todavia con patas
	pop hl			;c42e
	ld a,h			;c42f
	call nc,pinta_patas		;c430   ; si robotRevienta - 3 >= 247
	ld hl,067f7h		;c433
	ld a,(hl)			;c436
	or a			;c437
	jr z,robot_blanco_cuerpo		;c438
	ld a,0ffh		;c43a
robot_blanco_cuerpo:
	ld (hl),a			;c43c
	inc hl			;c43d
	ld a,(0c686h)		;c43e   ; la caja del cuerpo
	add a,004h		;c441   ; de la cuarta columna
	ld (hl),a			;c443
	inc hl			;c444
	inc hl			;c445
	add a,00ch		;c446
	ld (hl),a			;c448   ; a la dieciseis
	dec hl			;c449
	ld a,(0c687h)		;c44a   ; robotAltura
	ld (hl),a			;c44d   ; desde la linea del cuerpo
	inc hl			;c44e
	inc hl			;c44f
	ld (hl),060h		;c450   ; hasta la 96
	call costado		;c452   ; el costado
	call lanzamisiles		;c455   ; y el lanzamisiles
	jp enemigo_siguiente		;c458

; ----------------------------------------------------------------------
; A, la postura: dos figuras de patas, una de cada lado
; ----------------------------------------------------------------------
pinta_patas:
	add a,a			;c45b   ; desde la figura 11
	ld hl,0c6c5h		;c45c   ; patasFiguras
	call suma_a_hl		;c45f   ; el dato que toca de patasFiguras
	ld a,(hl)			;c462
	add a,00bh		;c463
	call dibuja_figura		;c465
	inc hl			;c468
	ld a,(hl)			;c469
	add a,00bh		;c46a
	jp dibuja_figura		;c46c
bote:
	ld c,000h		;c46f   ; lo que baja el cuerpo al pisar: 2 en las posturas 7 y 13, 4 en las 8 y 14
	cp 007h		;c471
	jr z,bote_2		;c473
	cp 00dh		;c475
	jr nz,bote_4		;c477
bote_2:
	ld c,002h		;c479
bote_4:
	cp 008h		;c47b
	jr z,bote_4_pon		;c47d
	cp 00eh		;c47f
	ret nz			;c481
bote_4_pon:
	ld c,004h		;c482
	ret			;c484
costado:
	bit 0,(ix+001h)		;c485   ; lo que aguanta
	ret z			;c489   ; no lleva
	ld a,(067f2h)		;c48a
	or a			;c48d   ; roto?
	jr nz,costado_entero		;c48e
	res 0,(ix+001h)		;c490   ; ya no lo lleva
	ld hl,(0c686h)		;c494   ; robotVentana
	ld a,h			;c497   ; veinte lineas mas abajo
	add a,014h		;c498
	ld d,a			;c49a
	ld a,l			;c49b
	add a,003h		;c49c   ; y tres columnas a la derecha
	ld e,a			;c49e
	ld a,001h		;c49f   ; su explosion
	jp nueva_explosion		;c4a1   ; una explosion de la clase 1
costado_entero:
	ld c,a			;c4a4
	ld a,(0c68eh)		;c4a5   ; costadoAntes
	cp c			;c4a8
	jr z,costado_pinta		;c4a9
	ld a,c			;c4ab   ; le han dado: se mueve tres vueltas
	ld (0c68eh),a		;c4ac   ; a costadoAntes
	ld a,001h		;c4af
	ld (0c68dh),a		;c4b1   ; a costadoGolpe
costado_pinta:
	ld a,(0c68dh)		;c4b4   ; costadoGolpe
	ld hl,0c6aah		;c4b7   ; costadoFiguras
	call suma_a_hl		;c4ba   ; el dato que toca de costadoFiguras
	ld a,(hl)			;c4bd
	ld de,(0c686h)		;c4be   ; robotVentana
	or a			;c4c2
	call nz,dibuja_figura		;c4c3   ; la figura 17, o ninguna
	ld hl,067f3h		;c4c6   ; su caja
	ld (hl),e			;c4c9   ; columna de la izquierda
	ld a,d			;c4ca
	add a,010h		;c4cb   ; dieciseis lineas mas abajo
	ld d,a			;c4cd
	ld a,e			;c4ce
	add a,008h		;c4cf   ; ocho columnas
	inc hl			;c4d1
	ld (hl),d			;c4d2
	inc hl			;c4d3
	ld (hl),a			;c4d4
	inc hl			;c4d5
	ld a,d			;c4d6   ; y ocho lineas de alto
	add a,008h		;c4d7
	ld (hl),a			;c4d9
	ld a,(0c68dh)		;c4da   ; costadoGolpe
	or a			;c4dd
	ret z			;c4de   ; si costadoGolpe es 0
	inc a			;c4df   ; un paso mas: del 3 al 0
	and 003h		;c4e0
	ld (0c68dh),a		;c4e2   ; a costadoGolpe
	ret			;c4e5
lanzamisiles:
	ld a,(0c68fh)		;c4e6   ; compuerta
	bit 7,a		;c4e9   ; roto
	ret nz			;c4eb   ; si el bit 7 de compuerta es 1
	ld hl,067e8h		;c4ec   ; blancos
	ld a,(0cd50h)		;c4ef   ; decoradoParado
	or a			;c4f2
	jr nz,lanzamisiles_mira		;c4f3   ; si decoradoParado no es 0
	ld a,(ix+003h)		;c4f5   ; mientras no empieza la pelea, no le hacen nada
	ld (hl),a			;c4f8
lanzamisiles_mira:
	ld a,(hl)			;c4f9
	or a			;c4fa
	jr nz,lanzamisiles_entero		;c4fb   ; a lanzamisiles_entero
	ld hl,0c68fh		;c4fd   ; compuerta
	set 7,(hl)		;c500   ; se acaba de romper
	ld de,(0c686h)		;c502   ; robotVentana
	ld hl,0c5b4h		;c506   ; explosionesLanzamisiles
	call varias_explosiones		;c509   ; cuatro explosiones
	bit 1,(ix+001h)		;c50c   ; lo que aguanta
	ret nz			;c510   ; si lleva piloto, el robot sigue
robot_vencido:
	ld a,0ffh		;c511   ; empieza a deshacerse
	ld (0c68ch),a		;c513   ; a robotRevienta
	xor a			;c516
	ld (067edh),a		;c517   ; sin blancos
	ld (067f2h),a		;c51a
	ld (067e8h),a		;c51d   ; a blancos
	ld (0cd4fh),a		;c520   ; y el decorado vuelve a correr
	ld (0cd50h),a		;c523   ; a decoradoParado
	ret			;c526
lanzamisiles_entero:
	ld a,(0be8eh)		;c527   ; misilVuelo
	cp 0ffh		;c52a   ; hay un misil por el aire?
	jr nz,lanzamisiles_pinta		;c52c   ; si misilVuelo no es 255: a lanzamisiles_pinta
	ld a,(0c697h)		;c52e
	dec a			;c531
	ld (0c697h),a		;c532
	jr nz,lanzamisiles_pinta		;c535   ; a lanzamisiles_pinta
	ld a,(0c693h)		;c537   ; le toca otro
	ld (0c697h),a		;c53a
	ld a,(0cd50h)		;c53d   ; decoradoParado
	or a			;c540
	jr z,lanzamisiles_pinta		;c541   ; si decoradoParado es 0: a lanzamisiles_pinta
	ld a,001h		;c543
	ld (0c68fh),a		;c545   ; a compuerta
	ld hl,(0c686h)		;c548   ; la compuerta se abre
	ld a,h			;c54b   ; dieciseis lineas mas abajo
	add a,010h		;c54c   ; el misil sale 16 lineas mas abajo
	ld h,a			;c54e
	dec l			;c54f   ; y dos columnas a la izquierda
	dec l			;c550
	ld (0be8fh),hl		;c551   ; a misilSitio
	ld (0be91h),hl		;c554   ; a misilSitio2
	xor a			;c557
	ld (0be93h),a		;c558   ; a misilCae
	ld a,(0b954h)		;c55b   ; columnaVentana
	ld c,a			;c55e
	ld a,(0c686h)		;c55f   ; robotVentana
	sub c			;c562
	cp 010h		;c563   ; con el protagonista a menos de 16 columnas, cae enseguida
	ld a,083h		;c565   ; 0x83: el misil ya casi esta cayendo
	jr c,misil_sale		;c567   ; si robotVentana - columnaVentana < 16
	ld a,r		;c569   ; si no, vuela de 1 a 16 vueltas
	rrca			;c56b
	and 00fh		;c56c
misil_sale:
	inc a			;c56e
	ld (0be8eh),a		;c56f   ; a misilVuelo
	inc l			;c572   ; y el fogonazo, en la compuerta
	inc l			;c573
	ld a,003h		;c574   ; el fogonazo
	ex de,hl			;c576
	call nueva_explosion		;c577   ; una explosion de la clase 3
lanzamisiles_pinta:
	ld de,(0c686h)		;c57a   ; robotVentana
	ld a,(0c68fh)		;c57e   ; compuerta
	ld hl,0c6aeh		;c581   ; compuertaRetrocede
	call suma_a_hl		;c584   ; el dato que toca de compuertaRetrocede
	ld a,(hl)			;c587   ; cuanto retrocede
	add a,e			;c588   ; lo que retrocede la compuerta
	sub 002h		;c589   ; dos columnas menos
	ld e,a			;c58b
	ld a,d			;c58c
	add a,008h		;c58d   ; y ocho lineas mas abajo
	ld d,a			;c58f
	ld a,010h		;c590   ; la figura 16
	call dibuja_figura		;c592   ; la figura 16
	ld hl,067e9h		;c595   ; su caja
	ld (hl),e			;c598   ; columna de la izquierda
	inc hl			;c599
	ld (hl),d			;c59a   ; linea de arriba
	inc hl			;c59b
	ld a,e			;c59c   ; dieciocho columnas
	add a,012h		;c59d
	ld (hl),a			;c59f
	inc hl			;c5a0
	ld a,d			;c5a1   ; dieciseis lineas
	add a,010h		;c5a2
	ld (hl),a			;c5a4
	ld a,(0c68fh)		;c5a5   ; compuerta
	or a			;c5a8
	ret z			;c5a9   ; si compuerta es 0
	inc a			;c5aa   ; la postura siguiente
	cp 00bh		;c5ab   ; once posturas
	jr c,lanzamisiles_guarda		;c5ad   ; si compuerta + 1 < 11
	xor a			;c5af
lanzamisiles_guarda:
	ld (0c68fh),a		;c5b0   ; a compuerta
	ret			;c5b3

; ----------------------------------------------------------------------
; DATOS explosionesLanzamisiles: Cuantas, y de cada una columna, linea y clase
;   0xc5b4..0xc5be  (10 bytes)
DATA_explosionesLanzamisiles:
	defb 003h	; c5b4
	defb 002h,00ch,001h	; c5b5
	defb 008h,016h,000h	; c5b8
	defb 00ch,010h,001h	; c5bb

; ======================================================================
; CODIGO 0xc5be..0xc67c  (190 bytes)
; ======================================================================


piloto:
	bit 1,(ix+001h)		;c5be   ; no lleva
	ret z			;c5c2   ; si el bit 1 de lo que aguanta es 0
	ld hl,067edh		;c5c3
	ld a,(hl)			;c5c6
	push af			;c5c7
	ld c,a			;c5c8
	ld a,(0c68fh)		;c5c9   ; mientras quede el lanzamisiles, al piloto no le hacen nada
	bit 7,a		;c5cc
	jr nz,piloto_barra		;c5ce   ; si el bit 7 de compuerta es 1
	ld a,(ix+003h)		;c5d0   ; cada cuanto dispara
	ld (hl),a			;c5d3
	ld c,a			;c5d4
piloto_barra:
	ld a,(0ce94h)		;c5d5
	cp 002h		;c5d8   ; el segundo robot aguanta la mitad que el tercero
	jr z,piloto_barra_2		;c5da
	srl c		;c5dc   ; a la mitad: la barra tiene 32 lineas y el de la fase 3 aguanta 64
piloto_barra_2:
	ld a,c			;c5de
	call barra_enemigo		;c5df
	pop af			;c5e2
	or a			;c5e3   ; le quedan golpes?
	jr nz,piloto_vivo		;c5e4
	res 1,(ix+001h)		;c5e6   ; derribado
	ld de,(0c686h)		;c5ea   ; robotVentana
	ld a,d			;c5ee   ; veinte lineas mas arriba
	sub 014h		;c5ef
	ld d,a			;c5f1
	ld hl,0c6e3h		;c5f2   ; explosionesArriba
	call varias_explosiones		;c5f5   ; explosionesArriba
	jp robot_vencido		;c5f8
piloto_vivo:
	ld a,(0c68bh)		;c5fb   ; pilotoSube
	or a			;c5fe   ; aun esta subiendo
	jr z,piloto_dispara		;c5ff   ; si pilotoSube es 0
	sub 002h		;c601   ; dos lineas por vuelta
	ld (0c68bh),a		;c603   ; a pilotoSube
	jr piloto_lado		;c606
piloto_dispara:
	ld a,(0c696h)		;c608
	dec a			;c60b
	ld (0c696h),a		;c60c   ; le toca
	jr nz,piloto_lado		;c60f
	ld a,(0c692h)		;c611
	ld (0c696h),a		;c614
	ld a,(0c68ch)		;c617   ; robotRevienta
	ld hl,(0c686h)		;c61a   ; robotVentana
	call dispara_desde		;c61d
piloto_lado:
	ld de,(0c686h)		;c620   ; robotVentana
	ld a,(0c688h)		;c624   ; robotPaso
	cpl			;c627   ; levantado apunta hacia abajo (18); bajado, de frente (19)
	rrca			;c628
	and 001h		;c629
	ld (0c68ch),a		;c62b   ; una figura u otra segun lo levantado que este
	ld a,(0b954h)		;c62e   ; columnaVentana
	ld c,a			;c631
	ld a,(0c686h)		;c632   ; robotVentana
	sub c			;c635
	cp 018h		;c636
	jr nc,piloto_pinta		;c638   ; si robotVentana - columnaVentana >= 24
	xor a			;c63a   ; con el protagonista cerca, apunta hacia abajo
	ld (0c68ch),a		;c63b   ; a robotRevienta
piloto_pinta:
	ld a,(0c68bh)		;c63e   ; pilotoSube
	add a,d			;c641   ; lo que le falta por bajar
	ld d,a			;c642
	ld a,(0c68ch)		;c643   ; robotRevienta
	add a,012h		;c646   ; de la figura 18 en adelante
	call dibuja_figura		;c648
	ld hl,067eeh		;c64b   ; su caja
	ld (hl),e			;c64e
	inc hl			;c64f
	ld a,d			;c650
	sub 018h		;c651   ; veinticuatro lineas mas arriba
	jr nc,piloto_caja		;c653
	xor a			;c655
piloto_caja:
	ld (hl),a			;c656
	inc hl			;c657
	ld a,e			;c658
	add a,00ch		;c659   ; doce columnas
	ld (hl),a			;c65b
	inc hl			;c65c
	ld (hl),d			;c65d
	ret			;c65e

; ----------------------------------------------------------------------
; Una bala desde HL (L, columna; H, linea). El bit 0 de A elige uno de los dos tiros de 0xC67C
; ----------------------------------------------------------------------
dispara_desde:
	push hl			;c65f
	ld hl,0c67ch		;c660   ; tiros
	rrca			;c663
	jr nc,dispara_desde_2		;c664
	ld hl,0c680h		;c666
dispara_desde_2:
	ld c,(hl)			;c669   ; lo que avanza en columnas
	inc hl			;c66a
	ld b,(hl)			;c66b   ; y en lineas
	inc hl			;c66c
	ld e,(hl)			;c66d   ; desde donde sale: columnas
	inc hl			;c66e
	ld d,(hl)			;c66f   ; y lineas
	pop hl			;c670
	ld a,l			;c671
	add a,e			;c672
	ld e,a			;c673
	ld a,h			;c674
	add a,d			;c675
	ld d,a			;c676
	ld a,001h		;c677
	jp nueva_bala		;c679   ; una bala de la clase 1

; ----------------------------------------------------------------------
; DATOS tiros: Dos tiros: lo que avanzan en columnas y lineas, y desde donde
;   salen
;   0xc67c..0xc684  (8 bytes)
DATA_tiros:
	defb 0feh,004h,0feh,008h	; c67c
	defb 0feh,002h,0fch,0feh	; c680

; ----------------------------------------------------------------------
; DATOS robotColumna: Su columna en el recorrido
;   0xc684..0xc686  (2 bytes)
DATA_robotColumna:
	defb 000h,000h	; c684

; ----------------------------------------------------------------------
; DATOS robotVentana: Su columna en la ventana
;   0xc686..0xc687  (1 bytes)
DATA_robotVentana:
	defb 000h	; c686

; ----------------------------------------------------------------------
; DATOS robotAltura: La linea del cuerpo
;   0xc687..0xc688  (1 bytes)
DATA_robotAltura:
	defb 000h	; c687

; ----------------------------------------------------------------------
; DATOS robotPaso: Bits 0 y 1, lo levantado que esta; bit 7, subiendo; bit 6,
;   bajando
;   0xc688..0xc689  (1 bytes)
DATA_robotPaso:
	defb 000h	; c688

; ----------------------------------------------------------------------
; DATOS robotPostura: Su postura al andar, de 0 a 16; 0xFF, sin andar
;   0xc689..0xc68b  (2 bytes)
DATA_robotPostura:
	defb 000h,000h	; c689

; ----------------------------------------------------------------------
; DATOS pilotoSube: Lineas que le faltan al piloto para asomar del todo
;   0xc68b..0xc68c  (1 bytes)
DATA_pilotoSube:
	defb 000h	; c68b

; ----------------------------------------------------------------------
; DATOS robotRevienta: De 0xFF hacia abajo, se esta deshaciendo; si no, la
;   figura del piloto
;   0xc68c..0xc68d  (1 bytes)
DATA_robotRevienta:
	defb 000h	; c68c

; ----------------------------------------------------------------------
; DATOS costadoGolpe: De 1 a 3, le acaban de dar
;   0xc68d..0xc68e  (1 bytes)
DATA_costadoGolpe:
	defb 000h	; c68d

; ----------------------------------------------------------------------
; DATOS costadoAntes: Lo que aguantaba en la vuelta anterior
;   0xc68e..0xc68f  (1 bytes)
DATA_costadoAntes:
	defb 000h	; c68e

; ----------------------------------------------------------------------
; DATOS compuerta: Postura de la compuerta; bit 7, roto
;   0xc68f..0xc690  (1 bytes)
DATA_compuerta:
	defb 000h	; c68f

; ----------------------------------------------------------------------
; DATOS robotTiempos: Los de este robot: entre vueltas de andar, entre subir y
;   bajar, entre disparos del piloto y entre misiles
;   0xc690..0xc694  (4 bytes)
DATA_robotTiempos:
	defb 000h,000h,000h,000h	; c690

; ----------------------------------------------------------------------
; DATOS robotCuentas: Lo que falta de cada uno
;   0xc694..0xc698  (4 bytes)
DATA_robotCuentas:
	defb 000h,000h,000h,000h	; c694

; ----------------------------------------------------------------------
; DATOS posturas: La figura de las patas en cada una de las 17 posturas; sobra
;   un byte
;   0xc698..0xc6aa  (18 bytes)
DATA_posturas:
	defb 002h,003h,004h,005h,006h,007h,008h,007h,006h,009h,00ah,00bh,00ch,00dh,00eh,00dh	; c698  ................
	defb 00ch,002h	; c6a8

; ----------------------------------------------------------------------
; DATOS costadoFiguras: La figura del costado: ninguna quieto, y la 17 al
;   recibir
;   0xc6aa..0xc6ae  (4 bytes)
DATA_costadoFiguras:
	defb 000h,011h,011h,011h	; c6aa

; ----------------------------------------------------------------------
; DATOS compuertaRetrocede: Las once posturas de la compuerta
;   0xc6ae..0xc6b9  (11 bytes)
DATA_compuertaRetrocede:
	defb 000h,002h,003h,004h,005h,005h,004h,003h,002h,001h,000h	; c6ae  ...........

; ----------------------------------------------------------------------
; DATOS robotTiemposDatos: Los cuatro tiempos de los tres robots
;   0xc6b9..0xc6c5  (12 bytes)
DATA_robotTiemposDatos:
	defb 0ffh,0ffh,000h,003h	; c6b9
	defb 014h,008h,00eh,00ah	; c6bd
	defb 004h,006h,008h,008h	; c6c1

; ----------------------------------------------------------------------
; DATOS patasFiguras: Quince parejas de figuras: la pata de delante y la de
;   detras
;   0xc6c5..0xc6e3  (30 bytes)
DATA_patasFiguras:
	defb 001h,001h	; c6c5
	defb 002h,002h	; c6c7
	defb 003h,003h	; c6c9
	defb 003h,002h	; c6cb
	defb 003h,001h	; c6cd
	defb 004h,002h	; c6cf
	defb 004h,003h	; c6d1
	defb 004h,003h	; c6d3
	defb 004h,003h	; c6d5
	defb 002h,003h	; c6d7
	defb 001h,003h	; c6d9
	defb 002h,004h	; c6db
	defb 003h,004h	; c6dd
	defb 003h,004h	; c6df
	defb 003h,004h	; c6e1

; ----------------------------------------------------------------------
; DATOS explosionesArriba: Las del piloto y la parte alta del robot
;   0xc6e3..0xc6f0  (13 bytes)
DATA_explosionesArriba:
	defb 004h	; c6e3
	defb 002h,018h,001h	; c6e4
	defb 009h,01eh,000h	; c6e7
	defb 004h,010h,000h	; c6ea
	defb 00bh,008h,001h	; c6ed

; ----------------------------------------------------------------------
; DATOS explosionesAbajo: Las de las patas
;   0xc6f0..0xc6fd  (13 bytes)
DATA_explosionesAbajo:
	defb 004h	; c6f0
	defb 006h,04eh,001h	; c6f1
	defb 00bh,040h,000h	; c6f4
	defb 00dh,03ah,001h	; c6f7
	defb 008h,032h,001h	; c6fa

; ======================================================================
; CODIGO 0xc6fd..0xc9fa  (765 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ----- El zancudo: un platillo con piloto sobre las patas del robot. No para el decorado -----
; ----------------------------------------------------------------------
zancudo:
	pop hl			;c6fd
	push hl			;c6fe
	bit 7,(hl)		;c6ff
	jr nz,zancudo_piensa		;c701   ; a zancudo_piensa
	set 7,(hl)		;c703
	inc hl			;c705
	ld c,(hl)			;c706   ; lo que aguanta
	inc hl			;c707
	ld b,(hl)			;c708   ; cada cuanto dispara
	inc hl			;c709
	inc hl			;c70a
	inc hl			;c70b
	ld de,(0ce93h)		;c70c   ; columnaRecorrido
	dec de			;c710   ; una columna antes de la que entra
	ld (hl),e			;c711
	inc hl			;c712
	ld (hl),d			;c713
	inc hl			;c714
	inc hl			;c715
	inc hl			;c716
	call blanco_libre		;c717
	jp c,no_sale		;c71a   ; si no lo hay
	ld (hl),e			;c71d   ; un blanco para el platillo
	inc hl			;c71e
	ld (hl),d			;c71f
	ld a,c			;c720   ; lo que aguanta
	ld (de),a			;c721
	inc hl			;c722
	call blanco_libre		;c723
	jp c,no_sale		;c726   ; si no lo hay
	ld (hl),e			;c729
	inc hl			;c72a   ; y otro, sin fin, para las patas
	ld (hl),d			;c72b
	ld a,0ffh		;c72c   ; 255: las patas no se rompen
	ld (de),a			;c72e
	inc hl			;c72f
	xor a			;c730
	ld (hl),a			;c731
	inc hl			;c732
	srl b		;c733   ; entre cuatro: el primer disparo, antes
	srl b		;c735
	ld (hl),b			;c737
	inc hl			;c738
	ld (hl),a			;c739
	jr zancudo		;c73a   ; a zancudo
zancudo_piensa:
	push hl			;c73c   ; sin sitio para los dos, no sale
	pop ix		;c73d
	call su_blanco		;c73f
	ld a,(hl)			;c742
	push af			;c743
	ld c,a			;c744
	add a,a			;c745   ; su barra: el triple de lo que aguanta
	add a,c			;c746   ; por tres
	call barra_enemigo		;c747
	pop af			;c74a
	or a			;c74b
	jr nz,zancudo_anda		;c74c   ; derribado
	ld (ix+000h),000h		;c74e   ; a tipo
	ld l,(ix+00bh)		;c752
	ld h,(ix+00ch)		;c755   ; hacia donde mira
	ld (hl),000h		;c758
	call su_sitio		;c75a
	ld hl,0c6e3h		;c75d   ; y el blanco de las patas
	call varias_explosiones		;c760   ; explosionesArriba
	ld hl,0c6f0h		;c763   ; explosionesAbajo
	call varias_explosiones		;c766   ; explosionesAbajo
	ld de,00dach		;c769   ; 35.000 puntos
	call suma_puntos		;c76c   ; 35000 puntos
	jp enemigo_siguiente		;c76f
zancudo_anda:
	ld l,(ix+005h)		;c772   ; su columna
	ld h,(ix+006h)		;c775   ; su columna, el byte alto
	and a			;c778
	ld de,(0b951h)		;c779   ; columnaProta
	sbc hl,de		;c77d
	jr nc,zancudo_postura		;c77f
	call pierde_vida		;c781   ; si el protagonista lo deja atras, muere
zancudo_postura:
	ld a,(ix+00dh)		;c784   ; su paso o su figura
	inc a			;c787
	cp 011h		;c788   ; las mismas 17 posturas
	jr c,zancudo_postura_pon		;c78a   ; si su paso o su figura + 1 < 17
	xor a			;c78c
zancudo_postura_pon:
	ld (ix+00dh),a		;c78d   ; a su paso o su figura
	ld hl,0c698h		;c790   ; posturas
	call suma_a_hl		;c793   ; el dato que toca de posturas
	ld a,(hl)			;c796
	cp 005h		;c797   ; y avanza en las mismas dos
	call z,zancudo_dos_columnas		;c799
	cp 00bh		;c79c
	call z,zancudo_dos_columnas		;c79e
	push af			;c7a1
	ld a,012h		;c7a2   ; el platillo, en la linea 18
	ld (ix+008h),a		;c7a4   ; a su altura
	call su_columna		;c7a7
	call pone_ventana		;c7aa
	inc e			;c7ad   ; dos columnas a la derecha
	inc e			;c7ae
	push de			;c7af
	ld a,d			;c7b0   ; el platillo, 32 lineas mas abajo que la ficha
	add a,020h		;c7b1
	ld d,a			;c7b3
	ld a,(ix+00fh)		;c7b4
	add a,012h		;c7b7   ; las figuras 18 y 19
	call dibuja_figura		;c7b9
	pop de			;c7bc
	call su_blanco		;c7bd   ; la caja del platillo
	inc hl			;c7c0
	ld (hl),e			;c7c1   ; columna de la izquierda
	inc hl			;c7c2
	ld a,d			;c7c3
	add a,008h		;c7c4   ; ocho lineas mas abajo
	ld (hl),a			;c7c6
	inc hl			;c7c7
	ld a,e			;c7c8
	add a,00ah		;c7c9   ; diez columnas
	ld (hl),a			;c7cb
	inc hl			;c7cc
	ld a,d			;c7cd
	add a,020h		;c7ce   ; hasta la linea 50
	ld (hl),a			;c7d0
	pop af			;c7d1
	push de			;c7d2
	dec e			;c7d3
	dec e			;c7d4
	call pinta_patas		;c7d5
	pop de			;c7d8
	ld l,(ix+00bh)		;c7d9
	ld h,(ix+00ch)		;c7dc   ; hacia donde mira
	inc hl			;c7df
	inc e			;c7e0
	ld (hl),e			;c7e1   ; de la columna siguiente
	inc hl			;c7e2
	ld a,d			;c7e3   ; y la de las patas
	add a,020h		;c7e4   ; desde la linea 50
	ld (hl),a			;c7e6
	inc hl			;c7e7
	ld a,e			;c7e8
	add a,006h		;c7e9   ; seis columnas
	ld (hl),a			;c7eb
	inc hl			;c7ec
	ld (hl),064h		;c7ed   ; hasta la 100
	ld a,(0b954h)		;c7ef   ; columnaVentana
	sub (ix+007h)		;c7f2   ; su columna en la ventana
	neg		;c7f5
	cp 018h		;c7f7   ; con el protagonista a menos de 24 columnas, apunta hacia abajo
	ld a,000h		;c7f9
	ccf			;c7fb
	adc a,000h		;c7fc
	ld (ix+00fh),a		;c7fe
	dec (ix+00eh)		;c801   ; cuenta para el disparo
	jr nz,zancudo_fin		;c804   ; si lo que falta para el disparo no es 0
	ld a,(ix+002h)		;c806   ; donde entra
	ld (ix+00eh),a		;c809   ; a lo que falta para el disparo
	call su_sitio		;c80c
	ex de,hl			;c80f
	ld a,h			;c810
	add a,020h		;c811   ; 32 lineas mas abajo
	ld h,a			;c813
	ld a,(ix+00fh)		;c814
	call dispara_desde		;c817
zancudo_fin:
	jp enemigo_siguiente		;c81a
zancudo_dos_columnas:
	ld l,(ix+005h)		;c81d   ; su columna
	ld h,(ix+006h)		;c820   ; su columna, el byte alto
	dec hl			;c823
	dec hl			;c824
	ld (ix+005h),l		;c825   ; a su columna
	ld (ix+006h),h		;c828   ; a su columna, el byte alto
	ret			;c82b

; ----------------------------------------------------------------------
; DE, un blanco libre de los diez de 0x67FC. Carry si no lo hay
; ----------------------------------------------------------------------
blanco_libre:
	push bc			;c82c
	push hl			;c82d
	ld hl,067fch		;c82e
	ld de,00005h		;c831
	ld b,00ah		;c834   ; diez
blanco_libre_busca:
	ld a,(hl)			;c836
	or a			;c837
	jr z,blanco_libre_si		;c838
	add hl,de			;c83a
	djnz blanco_libre_busca		;c83b   ; 10 veces
	pop hl			;c83d
	pop bc			;c83e
	scf			;c83f   ; acarreo: no hay
	ret			;c840
blanco_libre_si:
	ex de,hl			;c841
	pop hl			;c842
	pop bc			;c843
	and a			;c844
	ret			;c845
no_sale_2:
	pop bc			;c846
no_sale:
	pop hl			;c847
	ld (hl),000h		;c848   ; ficha libre otra vez
	jp enemigo_siguiente_2		;c84a

; ----------------------------------------------------------------------
; ----- El soldado -----
; ----------------------------------------------------------------------
soldado:
	pop hl			;c84d
	push hl			;c84e
	bit 7,(hl)		;c84f
	jr nz,soldado_piensa		;c851   ; a soldado_piensa
	call pon_en_marcha		;c853
	xor a			;c856
	ld (ix+007h),a		;c857   ; a su columna en la ventana
	ld (ix+00bh),a		;c85a
	ld (ix+00dh),a		;c85d   ; a su paso o su figura
	ld (ix+008h),034h		;c860   ; en la linea 52
	jr soldado		;c864

; ----------------------------------------------------------------------
; Lo comun de soldados, torretas y platillos: su blanco, su columna, el primer disparo y hacia donde mira
; ----------------------------------------------------------------------
pon_en_marcha:
	push hl			;c866
	pop ix		;c867
	set 7,(hl)		;c869   ; en marcha
	inc hl			;c86b
	call blanco_libre		;c86c
	jr c,no_sale_2		;c86f   ; sin blanco libre, no sale
	ld (ix+009h),e		;c871   ; a su blanco
	ld (ix+00ah),d		;c874   ; a su blanco, el byte alto
	ld a,(hl)			;c877   ; lo que aguanta
	ld (de),a			;c878
	ld (ix+00fh),a		;c879
	inc hl			;c87c
	push hl			;c87d
	ld a,(hl)			;c87e
	ld hl,(0ce93h)		;c87f   ; donde entra, contado desde la columna 64
	call suma_signo		;c882
	ld (ix+005h),l		;c885   ; a su columna
	ld (ix+006h),h		;c888   ; a su columna, el byte alto
	pop hl			;c88b
	inc hl			;c88c
	ld a,(hl)			;c88d
	srl a		;c88e   ; el primer disparo, en la cuarta parte de su tiempo
	srl a		;c890   ; entre cuatro
	ld (ix+00eh),a		;c892   ; a lo que falta para el disparo
	inc hl			;c895
	ld a,(hl)			;c896   ; el bit 7 de su cuarto dato: hacia donde mira
	and 080h		;c897   ; solo el lado
	ld (ix+00ch),a		;c899   ; a hacia donde mira
	ret			;c89c
soldado_piensa:
	push hl			;c89d
	pop ix		;c89e
	ld a,(ix+00dh)		;c8a0   ; su paso o su figura
	bit 3,a		;c8a3   ; bit 3: cayendo
	jr z,soldado_vivo		;c8a5   ; si el bit 3 de su paso o su figura es 0
	inc a			;c8a7
	and 00fh		;c8a8
	jr nz,soldado_cae		;c8aa   ; ocho figuras
soldado_fin:
	call quita_enemigo		;c8ac
	ld de,0036bh		;c8af   ; 8.750 puntos
	call suma_puntos		;c8b2   ; 8750 puntos
	jp enemigo_siguiente		;c8b5
soldado_cae:
	ld (ix+00dh),a		;c8b8   ; a su paso o su figura
	ld hl,0c9fah		;c8bb   ; explosionesSoldado
	call su_sitio		;c8be
	cp 00fh		;c8c1   ; en la ultima, tres explosiones
	call z,varias_explosiones		;c8c3
	jp soldado_pinta		;c8c6
soldado_vivo:
	ld hl,(0ce93h)		;c8c9   ; columnaRecorrido
	call su_columna		;c8cc
	and a			;c8cf   ; sin acarreo, para restar
	sbc hl,de		;c8d0
	ld a,l			;c8d2
	cp 046h		;c8d3
	jr nc,soldado_fin		;c8d5   ; se ha salido de la ventana; tambien suma los puntos
	ld a,(ix+00fh)		;c8d7
	or a			;c8da   ; sin golpes
	jr nz,soldado_toca		;c8db
	ld (ix+00dh),008h		;c8dd   ; empieza a caer
	ld a,(ix+004h)		;c8e1   ; lo que avanza y hacia donde
	rrca			;c8e4   ; hacia atras, a la mitad de lo que corria
	neg		;c8e5   ; al reves
	ld (ix+004h),a		;c8e7   ; a lo que avanza y hacia donde
	jp soldado_pinta		;c8ea
soldado_toca:
	ld l,(ix+005h)		;c8ed   ; su columna
	ld h,(ix+006h)		;c8f0   ; su columna, el byte alto
	and a			;c8f3
	ld de,(0b951h)		;c8f4   ; columnaProta
	sbc hl,de		;c8f8
	ld a,l			;c8fa
	add a,004h		;c8fb
	cp 008h		;c8fd   ; a cuatro columnas, mata
	jr nc,soldado_golpe		;c8ff
	call pierde_vida		;c901
soldado_golpe:
	call su_blanco		;c904
	ld a,(hl)			;c907
	cp (ix+00fh)		;c908   ; le han dado en esta vuelta?
	jr z,soldado_corre		;c90b
	ld (ix+00fh),a		;c90d
	or a			;c910
	jr nz,soldado_encaja		;c911   ; el ultimo
	ld (hl),0ffh		;c913   ; el blanco sigue ahi mientras cae
soldado_encaja:
	bit 0,(ix+00bh)		;c915
	jr nz,soldado_parado		;c919   ; parado, ni se inmuta
	ld (ix+00dh),007h		;c91b   ; corriendo, se dobla (7)
	jp soldado_pinta		;c91f
soldado_corre:
	bit 0,(ix+00bh)		;c922
	jr nz,soldado_parado		;c926   ; a soldado_parado
	call avanza		;c928   ; avanza
	ld a,(ix+00dh)		;c92b   ; su paso o su figura
	cp 003h		;c92e
	jr c,soldado_corre_paso		;c930   ; si su paso o su figura < 3
	ld a,002h		;c932
	jr soldado_corre_pon		;c934
soldado_corre_paso:
	inc a			;c936
	cp 003h		;c937   ; tres figuras de correr
	jr nz,soldado_corre_pon		;c939
	xor a			;c93b
soldado_corre_pon:
	ld (ix+00dh),a		;c93c   ; a su paso o su figura
	ld a,(ix+007h)		;c93f   ; su columna en la ventana
	cp 008h		;c942
	jr c,soldado_a_pintar		;c944   ; entre las columnas 8 y 55 puede pararse
	cp 038h		;c946
	jr nc,soldado_a_pintar		;c948   ; si su columna en la ventana >= 56
soldado_se_para:
	set 0,(ix+00bh)		;c94a
	ld a,r		;c94e
	and 002h		;c950   ; de pie (3) o rodilla en tierra (5)
	add a,003h		;c952
	ld (ix+00dh),a		;c954   ; a su paso o su figura
soldado_a_pintar:
	jr soldado_pinta		;c957   ; a soldado_pinta
soldado_parado:
	ld a,r		;c959
	rlca			;c95b
	rlca			;c95c
	rlca			;c95d
	and 003h		;c95e   ; una de cada cuatro vueltas cambia de postura
	jr z,soldado_se_para		;c960
	ld a,(ix+007h)		;c962   ; su columna en la ventana
	cp 008h		;c965   ; en el borde, vuelve a correr
	jr nc,soldado_dispara		;c967   ; si su columna en la ventana >= 8
	res 0,(ix+00bh)		;c969
soldado_dispara:
	dec (ix+00eh)		;c96d   ; cuenta para el disparo
	jr nz,soldado_apunta		;c970   ; si lo que falta para el disparo no es 0: a soldado_apunta
	ld a,(ix+003h)		;c972   ; cada cuanto dispara
	ld (ix+00eh),a		;c975   ; a lo que falta para el disparo
	inc (ix+00dh)		;c978   ; su paso o su figura
	ld a,(ix+007h)		;c97b   ; la figura del que dispara
	add a,00ah		;c97e
	ld e,a			;c980
	ld a,(ix+00dh)		;c981   ; su paso o su figura
	add a,a			;c984
	add a,a			;c985
	add a,(ix+008h)		;c986   ; su altura
	dec a			;c989
	ld d,a			;c98a   ; la linea del canion
	ld c,002h		;c98b   ; dos columnas por vuelta
	ld b,000h		;c98d
	bit 7,(ix+00ch)		;c98f   ; hacia donde mira
	jr z,soldado_dispara_ya		;c993   ; si el bit 7 de hacia donde mira es 0
	ld a,c			;c995   ; mirando a la izquierda, al reves
	neg		;c996
	ld c,a			;c998
	ld a,e			;c999
	sub 00eh		;c99a
	ld e,a			;c99c
soldado_dispara_ya:
	ld a,001h		;c99d
	push de			;c99f
	call nueva_bala		;c9a0   ; una bala de la clase 1
	pop de			;c9a3
	ld e,(ix+007h)		;c9a4   ; su columna en la ventana
	ld a,002h		;c9a7   ; el fogonazo
	xor (ix+00ch)		;c9a9   ; mas el lado
	call nueva_explosion		;c9ac
	jr soldado_pinta		;c9af
soldado_apunta:
	bit 0,(ix+00dh)		;c9b1   ; su paso o su figura
	jr nz,soldado_pinta		;c9b5   ; vuelve a la figura de antes de disparar
	dec (ix+00dh)		;c9b7   ; su paso o su figura
soldado_pinta:
	call su_columna		;c9ba
	call pone_ventana		;c9bd
	ld a,(ix+00dh)		;c9c0   ; su paso o su figura
	bit 3,a		;c9c3
	jr nz,soldado_pinta_cae		;c9c5   ; si el bit 3 de su paso o su figura es 1
	ld hl,0ca1eh		;c9c7   ; soldadoFiguras
	call suma_a_hl		;c9ca   ; el dato que toca de soldadoFiguras
soldado_pinta_2:
	ld a,(hl)			;c9cd
	or (ix+00ch)		;c9ce   ; hacia donde mira
	call dibuja_figura		;c9d1
	call su_blanco		;c9d4
	inc hl			;c9d7   ; su caja, hasta el suelo
	ld (hl),e			;c9d8   ; columna de la izquierda
	inc hl			;c9d9
	ld (hl),d			;c9da   ; linea de arriba
	inc hl			;c9db
	ld a,e			;c9dc
	add a,006h		;c9dd   ; seis columnas
	ld (hl),a			;c9df
	inc hl			;c9e0
	ld (hl),064h		;c9e1   ; hasta la linea 100
	jp enemigo_siguiente		;c9e3
soldado_pinta_cae:
	res 3,a		;c9e6
	add a,a			;c9e8
	ld hl,0ca26h		;c9e9   ; lo que baja y la figura
	call suma_a_hl		;c9ec   ; el dato que toca de soldadoCae
	push hl			;c9ef
	call avanza		;c9f0
	pop hl			;c9f3
	ld a,(hl)			;c9f4
	add a,d			;c9f5
	ld d,a			;c9f6
	inc hl			;c9f7
	jr soldado_pinta_2		;c9f8   ; a soldado_pinta_2

; ----------------------------------------------------------------------
; DATOS explosionesSoldado: Las del soldado al caer
;   0xc9fa..0xca04  (10 bytes)
DATA_explosionesSoldado:
	defb 003h	; c9fa
	defb 003h,028h,000h	; c9fb
	defb 0ffh,020h,001h	; c9fe
	defb 005h,023h,001h	; ca01

; ----------------------------------------------------------------------
; DATOS explosionesPlatillo: Las del platillo
;   0xca04..0xca11  (13 bytes)
DATA_explosionesPlatillo:
	defb 004h	; ca04
	defb 000h,010h,001h	; ca05
	defb 004h,00eh,000h	; ca08
	defb 001h,000h,000h	; ca0b
	defb 003h,004h,001h	; ca0e

; ----------------------------------------------------------------------
; DATOS explosionesTorreta: Las de la torreta y su brazo
;   0xca11..0xca1e  (13 bytes)
DATA_explosionesTorreta:
	defb 004h	; ca11
	defb 000h,011h,000h	; ca12
	defb 003h,00ch,001h	; ca15
	defb 002h,0fch,000h	; ca18
	defb 000h,0ech,001h	; ca1b

; ----------------------------------------------------------------------
; DATOS soldadoFiguras: Tres de correr, de pie apuntando y disparando, rodilla
;   en tierra apuntando y disparando, y doblado
;   0xca1e..0xca26  (8 bytes)
DATA_soldadoFiguras:
	defb 019h,01ah,01bh,015h,016h,017h,018h,01ch	; ca1e  ........

; ----------------------------------------------------------------------
; DATOS soldadoCae: Las ocho de caer: lo que baja y la figura
;   0xca26..0xca36  (16 bytes)
DATA_soldadoCae:
	defb 0ffh,01ch	; ca26
	defb 0ffh,01ch	; ca28
	defb 000h,01dh	; ca2a
	defb 002h,01dh	; ca2c
	defb 004h,01dh	; ca2e
	defb 008h,01eh	; ca30
	defb 00ch,01eh	; ca32
	defb 010h,01eh	; ca34

; ======================================================================
; CODIGO 0xca36..0xcc1f  (489 bytes)
; ======================================================================


avanza:
	ld l,(ix+005h)		;ca36   ; su columna mas su cuarto dato
	ld h,(ix+006h)		;ca39   ; su columna, el byte alto
	ld a,(ix+004h)		;ca3c   ; lo que avanza y hacia donde
	call suma_signo		;ca3f
	ld (ix+005h),l		;ca42   ; a su columna
	ld (ix+006h),h		;ca45   ; a su columna, el byte alto
	ret			;ca48

; ----------------------------------------------------------------------
; ----- El platillo: vuela de lado a lado, se da la vuelta y suelta la bola que persigue -----
; ----------------------------------------------------------------------
platillo:
	pop hl			;ca49
	push hl			;ca4a
	bit 7,(hl)		;ca4b
	jr nz,platillo_piensa		;ca4d   ; a platillo_piensa
	call pon_en_marcha		;ca4f
	ld (ix+008h),020h		;ca52   ; a 32 lineas del techo
	ld (ix+00dh),0ffh		;ca56   ; a su paso o su figura
	ld (ix+00fh),000h		;ca5a
	call su_columna		;ca5e
	call columna_en_ventana		;ca61
	ld (ix+007h),e		;ca64   ; a su columna en la ventana
	ld a,(ix+004h)		;ca67   ; lo que avanza y hacia donde
	or a			;ca6a
	ld a,0feh		;ca6b   ; dos columnas por vuelta, hacia donde entra
	jr z,platillo_empieza		;ca6d   ; si lo que avanza y hacia donde es 0
	ld a,002h		;ca6f
platillo_empieza:
	ld (ix+00bh),a		;ca71
	jr platillo		;ca74   ; a platillo
platillo_piensa:
	push hl			;ca76
	pop ix		;ca77
	call su_blanco		;ca79
	ld a,(hl)			;ca7c
	or a			;ca7d   ; le quedan golpes?
	jr nz,platillo_vivo		;ca7e
	ld hl,0ca04h		;ca80   ; explosionesPlatillo
	call su_sitio		;ca83
	call varias_explosiones		;ca86
	ld (ix+000h),000h		;ca89   ; a tipo
	ld de,000efh		;ca8d   ; 2.390 puntos
	call suma_puntos		;ca90   ; 2390 puntos
	jp enemigo_siguiente		;ca93
platillo_vivo:
	call suelta_bola		;ca96   ; suelta la bola?
	bit 7,(ix+00fh)		;ca99   ; dandose la vuelta, no se mueve
	jr nz,platillo_figura		;ca9d   ; a platillo_figura
	bit 7,(ix+00bh)		;ca9f   ; va hacia la izquierda
	ld a,(ix+007h)		;caa3   ; su columna en la ventana
	jr z,platillo_derecha		;caa6
	cp 008h		;caa8
	jr nc,platillo_altura		;caaa   ; si su columna en la ventana >= 8
	ld (ix+00bh),002h		;caac   ; en el borde, media vuelta
	jr platillo_media_vuelta		;cab0
platillo_derecha:
	cp 038h		;cab2
	jr c,platillo_altura		;cab4
	cp 03dh		;cab6
	jr nc,platillo_altura		;cab8
	ld (ix+00bh),0feh		;caba   ; en el otro, tambien
platillo_media_vuelta:
	ld a,(ix+00fh)		;cabe
	and 078h		;cac1   ; conserva lo demas de su estado
	or 080h		;cac3   ; bit 7: dandose la vuelta, desde la primera postura
	ld (ix+00fh),a		;cac5
platillo_altura:
	ld a,(ix+008h)		;cac8   ; su altura
	bit 7,(ix+00dh)		;cacb   ; subiendo o bajando
	jr z,platillo_altura_2		;cacf   ; si el bit 7 de su paso o su figura es 0
	cp 008h		;cad1
	jr nc,platillo_figura		;cad3   ; si su altura >= 8
	ld a,r		;cad5
	and 001h		;cad7   ; arriba: baja a una o dos lineas por vuelta
	inc a			;cad9
platillo_altura_pon:
	ld (ix+00dh),a		;cada   ; a su paso o su figura
	jr platillo_figura		;cadd
platillo_altura_2:
	cp 03ch		;cadf
	jr c,platillo_figura		;cae1
	ld a,r		;cae3   ; abajo: sube
	rrca			;cae5
	and 001h		;cae6
	inc a			;cae8
	neg		;cae9
	jr platillo_altura_pon		;caeb
platillo_figura:
	bit 7,(ix+00fh)		;caed
	jr z,platillo_vuela		;caf1   ; dandose la vuelta?
	ld a,(ix+00fh)		;caf3   ; ocho posturas de darse la vuelta: cuerpo y canion
	and 007h		;caf6
	push af			;caf8
	add a,a			;caf9
	ld hl,0cc59h		;cafa   ; platilloVuelta
	call suma_a_hl		;cafd   ; el dato que toca de platilloVuelta
	ld a,(hl)			;cb00
	xor (ix+00ch)		;cb01   ; hacia donde mira
	ld c,a			;cb04   ; el cuerpo
	inc hl			;cb05
	ld a,(hl)			;cb06
	xor (ix+00ch)		;cb07   ; hacia donde mira
	ld b,a			;cb0a   ; y el canion
	call pinta_platillo		;cb0b
	pop af			;cb0e
	cp 007h		;cb0f   ; la ultima
	jr nz,platillo_vuelta_sig		;cb11
	ld a,(ix+00fh)		;cb13   ; mira al otro lado
	and 078h		;cb16
	ld (ix+00fh),a		;cb18
	ld a,(ix+00ch)		;cb1b   ; hacia donde mira
	xor 080h		;cb1e
	ld (ix+00ch),a		;cb20   ; a hacia donde mira
	jp enemigo_siguiente		;cb23
platillo_vuelta_sig:
	inc (ix+00fh)		;cb26
	jp enemigo_siguiente		;cb29
platillo_vuela:
	ld l,(ix+005h)		;cb2c   ; avanza
	ld h,(ix+006h)		;cb2f   ; su columna, el byte alto
	ld a,(ix+00bh)		;cb32
	call suma_signo		;cb35
	ld (ix+005h),l		;cb38   ; a su columna
	ld (ix+006h),h		;cb3b   ; a su columna, el byte alto
	ld a,(ix+008h)		;cb3e   ; su altura
	add a,(ix+00dh)		;cb41   ; su paso o su figura
	ld (ix+008h),a		;cb44   ; y sube o baja
	bit 7,(ix+00bh)		;cb47
	ld a,(ix+007h)		;cb4b   ; su columna en la ventana
	jr z,platillo_canion_2		;cb4e
	cp 010h		;cb50
	jr nc,platillo_apunta		;cb52   ; si su columna en la ventana >= 16

; ----------------------------------------------------------------------
; El canion se inclina hacia donde esta el protagonista
; ----------------------------------------------------------------------
platillo_canion:
	bit 6,(ix+00fh)		;cb54
	jr z,platillo_canion_sube		;cb58
	res 6,(ix+00fh)		;cb5a
	jr platillo_pinta		;cb5e   ; a platillo_pinta
platillo_canion_sube:
	ld a,(ix+00fh)		;cb60
	and 018h		;cb63
	jr z,platillo_pinta		;cb65   ; a platillo_pinta
	ld a,(ix+00fh)		;cb67
	sub 008h		;cb6a   ; un paso menos de inclinacion
	ld (ix+00fh),a		;cb6c
	jr platillo_pinta		;cb6f   ; a platillo_pinta
platillo_canion_2:
	cp 034h		;cb71
	jr nc,platillo_canion		;cb73
platillo_apunta:
	ld hl,(0b951h)		;cb75   ; columnaProta
	call su_columna		;cb78
	and a			;cb7b   ; sin acarreo, para restar
	sbc hl,de		;cb7c
	ld a,h			;cb7e
	cpl			;cb7f
	xor (ix+00ch)		;cb80   ; el protagonista queda detras?
	rrca			;cb83   ; el signo de lo que los separa, al bit 6
	and 040h		;cb84
	ld h,a			;cb86
	ld a,(ix+00fh)		;cb87
	and 0bfh		;cb8a
	or h			;cb8c   ; bit 6: apunta y espera
	ld (ix+00fh),a		;cb8d
	ld c,003h		;cb90
	ld a,(ix+008h)		;cb92   ; su altura
	cp 00ah		;cb95   ; cuanto mas alto, menos inclinado
	jr c,platillo_apunta_pon		;cb97   ; si su altura < 10
	dec c			;cb99
	cp 014h		;cb9a
	jr c,platillo_apunta_pon		;cb9c   ; si su altura < 20
	dec c			;cb9e
	cp 030h		;cb9f
	jr c,platillo_apunta_pon		;cba1   ; si su altura < 48
	dec c			;cba3
platillo_apunta_pon:
	rlc c		;cba4   ; a los bits 3 y 4
	rlc c		;cba6
	rlc c		;cba8
	ld a,(ix+00fh)		;cbaa   ; a su sitio, los bits 3 y 4
	and 0e7h		;cbad
	or c			;cbaf
	ld (ix+00fh),a		;cbb0
platillo_pinta:
	ld a,024h		;cbb3   ; el cuerpo, la figura 36
	xor (ix+00ch)		;cbb5   ; hacia donde mira
	ld c,a			;cbb8
	ld a,(ix+00fh)		;cbb9
	push af			;cbbc
	rrca			;cbbd   ; los bits 3 y 4 del estado: la inclinacion
	rrca			;cbbe
	rrca			;cbbf
	and 003h		;cbc0
	add a,020h		;cbc2
	xor (ix+00ch)		;cbc4   ; el canion, de la 32 a la 35
	ld b,a			;cbc7
	pop af			;cbc8
	rlca			;cbc9
	and 080h		;cbca   ; el bit 0, al 7
	xor b			;cbcc
	ld b,a			;cbcd
	push bc			;cbce
	call pinta_platillo		;cbcf
	pop bc			;cbd2
	bit 7,(ix+00fh)		;cbd3
	jp nz,enemigo_siguiente		;cbd7
	dec (ix+00eh)		;cbda   ; cuenta para el disparo
	jp nz,enemigo_siguiente		;cbdd   ; si lo que falta para el disparo no es 0
	ld a,(ix+003h)		;cbe0   ; cada cuanto dispara
	ld (ix+00eh),a		;cbe3   ; a lo que falta para el disparo
	ld a,b			;cbe6
	sub 020h		;cbe7
	and 003h		;cbe9
	call dispara_canion		;cbeb
	jp enemigo_siguiente		;cbee

; ----------------------------------------------------------------------
; A, la inclinacion; el bit 7 de B, hacia donde mira. Lo usan la torreta y el platillo
; ----------------------------------------------------------------------
dispara_canion:
	add a,a			;cbf1
	add a,a			;cbf2   ; cuatro bytes por inclinacion
	ld hl,0cc1fh		;cbf3   ; canionTiros
	call suma_a_hl		;cbf6   ; de donde sale y lo que avanza
	bit 7,b		;cbf9
	ld e,(hl)			;cbfb   ; columna
	inc hl			;cbfc
	ld d,(hl)			;cbfd   ; linea
	inc hl			;cbfe
	ld c,(hl)			;cbff   ; lo que avanza en columnas
	inc hl			;cc00
	ld b,(hl)			;cc01   ; y en lineas
	jr z,dispara_canion_2		;cc02
	ld a,c			;cc04
	neg		;cc05   ; al reves
	ld c,a			;cc07
	ld a,006h		;cc08   ; y la columna, desde el otro lado
	sub e			;cc0a
	ld e,a			;cc0b
dispara_canion_2:
	ld a,(ix+007h)		;cc0c   ; su columna en la ventana
	add a,e			;cc0f
	ld e,a			;cc10
	ld a,(ix+008h)		;cc11   ; su altura
	add a,d			;cc14
	ld d,a			;cc15
	ld a,r		;cc16
	and 001h		;cc18   ; una bala de las dos figuras
	inc a			;cc1a
	call nueva_bala		;cc1b
	ret			;cc1e

; ----------------------------------------------------------------------
; DATOS canionTiros: Las cuatro inclinaciones: columna y linea de la boca, y
;   lo que avanza la bala
;   0xcc1f..0xcc2f  (16 bytes)
DATA_canionTiros:
	defb 0fdh,008h,0feh,000h	; cc1f
	defb 0fdh,00eh,0feh,003h	; cc23
	defb 0feh,016h,0feh,004h	; cc27
	defb 0ffh,020h,0ffh,004h	; cc2b

; ======================================================================
; CODIGO 0xcc2f..0xcc59  (42 bytes)
; ======================================================================


pinta_platillo:
	push bc			;cc2f   ; C, el cuerpo; B, el canion
	call su_columna		;cc30
	call pone_ventana		;cc33
	pop bc			;cc36
	ld a,c			;cc37
	call dibuja_figura		;cc38
	ld a,b			;cc3b
	call dibuja_figura		;cc3c
	call su_blanco		;cc3f   ; su caja
	inc hl			;cc42
	ld (hl),e			;cc43
	inc hl			;cc44
	ld a,d			;cc45
	sub 00eh		;cc46   ; catorce lineas mas arriba
	bit 7,a		;cc48
	jr z,pinta_platillo_caja		;cc4a
	xor a			;cc4c   ; sin pasar del techo
pinta_platillo_caja:
	ld (hl),a			;cc4d
	inc hl			;cc4e
	ld a,e			;cc4f
	add a,006h		;cc50   ; seis columnas
	ld (hl),a			;cc52
	inc hl			;cc53
	ld a,d			;cc54
	add a,010h		;cc55   ; dieciseis lineas mas abajo
	ld (hl),a			;cc57
	ret			;cc58

; ----------------------------------------------------------------------
; DATOS platilloVuelta: Ocho parejas de figuras: cuerpo y canion. El bit 7,
;   del reves
;   0xcc59..0xcc69  (16 bytes)
DATA_platilloVuelta:
	defb 024h,020h	; cc59
	defb 024h,020h	; cc5b
	defb 025h,020h	; cc5d
	defb 026h,020h	; cc5f
	defb 0a5h,027h	; cc61
	defb 0a4h,028h	; cc63
	defb 0a4h,0a7h	; cc65
	defb 0a4h,0a7h	; cc67

; ======================================================================
; CODIGO 0xcc69..0xccdc  (115 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LAS FIGURAS =====
; Una figura son varias piezas con mascara. A, la figura (bit 7, del reves); D, la linea; E, la columna
; ----------------------------------------------------------------------
dibuja_figura:
	push ix		;cc69
	push de			;cc6b
	push bc			;cc6c
	push hl			;cc6d
	call figura		;cc6e
	pop hl			;cc71
	pop bc			;cc72
	pop de			;cc73
	pop ix		;cc74
	ret			;cc76
figura:
	push af			;cc77
	and 080h		;cc78   ; del reves o no: lo lee la rutina que busca la pieza
	ld (0ccdch),a		;cc7a   ; a espejo
	pop af			;cc7d
	and 07fh		;cc7e
	add a,a			;cc80
	ld hl,06c98h		;cc81   ; figurasTabla
	call suma_a_hl		;cc84   ; el dato que toca de figurasTabla
	ld a,(hl)			;cc87   ; HL = la palabra que hay ahi
	inc hl			;cc88
	ld h,(hl)			;cc89
	ld l,a			;cc8a
figura_pieza:
	ld a,(hl)			;cc8b
	cp 0ffh		;cc8c   ; fin de la lista
	ret z			;cc8e
	add a,031h		;cc8f   ; las primeras 49 piezas son del decorado
	push de			;cc91
	push af			;cc92
	inc hl			;cc93
	ld a,(0ccdch)		;cc94   ; espejo
	or a			;cc97
	jr z,figura_columna		;cc98   ; si espejo es 0
	pop af			;cc9a
	push af			;cc9b
	call ancho_de_pieza		;cc9c   ; del reves, la columna se cuenta desde el otro lado: seis menos el ancho menos la suya
	ld a,e			;cc9f
	add a,006h		;cca0   ; seis
	sub c			;cca2   ; menos el ancho
	sub (hl)			;cca3   ; menos la suya
	jr figura_columna_2		;cca4
figura_columna:
	ld a,e			;cca6
	add a,(hl)			;cca7   ; mas la de la figura
figura_columna_2:
	bit 7,a		;cca8
	jr z,figura_linea		;ccaa
	add a,050h		;ccac   ; si se sale por la izquierda, entra por el final de la linea de arriba: el bufer es seguido
	dec d			;ccae   ; a la linea de encima
figura_linea:
	ld e,a			;ccaf
	inc hl			;ccb0
	ld a,d			;ccb1
	add a,(hl)			;ccb2
	ld d,a			;ccb3   ; mas la linea de la figura
	inc hl			;ccb4
	pop af			;ccb5
	cp 049h		;ccb6   ; la pieza 0x49, la sombra de los pies,
	jr nz,figura_pinta		;ccb8
	push af			;ccba
	ld a,d			;ccbb   ; la linea en la que cae
	cp 05eh		;ccbc   ; no baja de la linea 94
	jr c,figura_sombra		;ccbe
	ld d,05eh		;ccc0   ; 94
figura_sombra:
	pop af			;ccc2
figura_pinta:
	push hl			;ccc3
	ex de,hl			;ccc4
	call pieza_recortada		;ccc5   ; sus medidas, y el recorte por arriba y por abajo
	or a			;ccc8
	jr z,figura_siguiente		;ccc9   ; no se ve
	call guarda_fondo		;cccb   ; guarda lo que tapa
	call pinta_pieza_mascara		;ccce   ; y la pinta. Al protagonista le cambian esta direccion por la de un ret para que parpadee
figura_siguiente:
	pop hl			;ccd1
	pop de			;ccd2
	jr figura_pieza		;ccd3   ; a figura_pieza
ancho_de_pieza:
	push de			;ccd5
	call medidas_pieza		;ccd6
	ld c,e			;ccd9
	pop de			;ccda
	ret			;ccdb

; ----------------------------------------------------------------------
; ESPEJO 0xccdc..0xccdd  (1 bytes): 0x80: las piezas, vistas en el espejo
; ----------------------------------------------------------------------
	org 0x0ccdd

; ======================================================================
; CODIGO 0xccdd..0xcd4f  (114 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL DECORADO =====
; ----------------------------------------------------------------------
prepara_fase:
	call borra_bufer		;ccdd   ; el bufer, a cero
	xor a			;cce0
	ld (0cd4fh),a		;cce1   ; no hay robot
	ld (0cd50h),a		;cce4   ; ni esta parado el decorado
	ld (0ce92h),a		;cce7   ; nada en pantalla todavia
	ld hl,(0ce93h)		;ccea   ; columnaRecorrido
	ld de,0014ah		;cced
	call compara_hl_de		;ccf0   ; columnaRecorrido con la columna 0x14A
	ld de,00000h		;ccf3   ; fase 1: su principio, su decorado y sus enemigos
	ld bc,0682eh		;ccf6   ; decoradoFase1
	ld ix,0bf2ch		;ccf9   ; salidasFase1
	jr c,prepara_fase_2		;ccfd   ; si columnaRecorrido < 330
	ld de,00280h		;ccff   ; diez columnas de margen: a quien muere peleando con el robot se le deja en su fase
	call compara_hl_de		;cd02   ; columnaRecorrido con la columna 0x280
	ld de,00140h		;cd05   ; fase 2
	ld bc,06891h		;cd08   ; decoradoFase2
	ld ix,0bfc6h		;cd0b   ; salidasFase2
	jr c,prepara_fase_2		;cd0f   ; si columnaRecorrido < 640
	ld de,00280h		;cd11   ; fase 3
	ld bc,068f4h		;cd14   ; decoradoFase3
	ld ix,0c08ah		;cd17   ; salidasFase3
prepara_fase_2:
	ld (0ce93h),de		;cd1b   ; a columnaRecorrido
	ld (0ce8fh),bc		;cd1f   ; a pDecorado
	ld (0bf20h),ix		;cd23   ; a pSalidas
	ld a,00fh		;cd27
	ld (0ce8eh),a		;cd29   ; un contador de la primera parte: aqui el suelo va en los bloques y nadie lo lee
	ld b,040h		;cd2c   ; llena las 64 columnas de la ventana
prepara_fase_corre:
	push bc			;cd2e
	call corre_decorado		;cd2f
	pop bc			;cd32
	djnz prepara_fase_corre		;cd33
	xor a			;cd35
	ld hl,0672ah		;cd36   ; las cuatro fichas de enemigos, a cero
	ld de,0672bh		;cd39
	ld bc,0003fh		;cd3c   ; 64 bytes
	ld (hl),a			;cd3f
	ldir		;cd40
	ld hl,067c0h		;cd42   ; y las ocho balas
	ld de,067c1h		;cd45
	ld bc,00027h		;cd48   ; 40 bytes
	ld (hl),a			;cd4b
	ldir		;cd4c
	ret			;cd4e

; ----------------------------------------------------------------------
; DATOS hayRobot: Con 1, hay un robot vivo
;   0xcd4f..0xcd50  (1 bytes)
DATA_hayRobot:
	defb 000h	; cd4f

; ----------------------------------------------------------------------
; DATOS decoradoParado: Con 1, empieza la pelea con el robot y el decorado no
;   corre
;   0xcd50..0xcd51  (1 bytes)
DATA_decoradoParado:
	defb 000h	; cd50

; ----------------------------------------------------------------------
; DATOS unRet: Un ret: se pone en vez de la rutina que pinta para que el
;   protagonista parpadee
;   0xcd51..0xcd52  (1 bytes)
DATA_unRet:
	defb 0c9h	; cd51

; ======================================================================
; CODIGO 0xcd52..0xcda9  (87 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== GUARDAR Y REPONER LO QUE TAPAN LAS FIGURAS =====
; ----------------------------------------------------------------------
guarda_fondo:
	push bc			;cd52
	push de			;cd53
	push hl			;cd54
	ex de,hl			;cd55
	ld hl,(0cda9h)		;cd56   ; una lista desde 0x6466: medidas, sitio en la ventana y donde se ha guardado
	ld (hl),c			;cd59
	inc hl			;cd5a
	ld (hl),b			;cd5b
	inc hl			;cd5c
	ld (hl),e			;cd5d
	inc hl			;cd5e
	ld (hl),d			;cd5f
	inc hl			;cd60
	ld de,(0cdabh)		;cd61   ; pFondoGuardado
	ld (hl),e			;cd65
	inc hl			;cd66
	ld (hl),d			;cd67
	inc hl			;cd68
	ld (0cda9h),hl		;cd69   ; a pListaFondo
	pop hl			;cd6c
	push hl			;cd6d
	call guarda_rectangulo		;cd6e   ; copia el rectangulo a partir de 0x42B0
	ld (0cdabh),hl		;cd71   ; a pFondoGuardado
	pop hl			;cd74
	pop de			;cd75
	pop bc			;cd76
	ret			;cd77

; ----------------------------------------------------------------------
; Repone los rectangulos del ultimo al primero
; ----------------------------------------------------------------------
deshace:
	ld hl,(0cda9h)		;cd78   ; pListaFondo
	dec hl			;cd7b
	ld d,(hl)			;cd7c
	dec hl			;cd7d
	ld e,(hl)			;cd7e
	ld a,e			;cd7f
	or d			;cd80   ; un cero: no quedan
	jr z,vacia_lista		;cd81
	dec hl			;cd83
	push de			;cd84
	ld d,(hl)			;cd85
	dec hl			;cd86
	ld e,(hl)			;cd87
	dec hl			;cd88
	ld b,(hl)			;cd89
	dec hl			;cd8a
	ld c,(hl)			;cd8b
	ld (0cda9h),hl		;cd8c   ; a pListaFondo
	ex de,hl			;cd8f
	pop de			;cd90
	call repone_rectangulo		;cd91
	jr deshace		;cd94
vacia_lista:
	ld hl,06466h		;cd96
	ld (0cda9h),hl		;cd99   ; a pListaFondo
	ld hl,00000h		;cd9c   ; un cero delante de la lista
	ld (06464h),hl		;cd9f   ; a listaFondo
	ld hl,042b0h		;cda2   ; y lo guardado, desde 0x42B0
	ld (0cdabh),hl		;cda5   ; a pFondoGuardado
	ret			;cda8

; ----------------------------------------------------------------------
; DATOS pListaFondo: El final de la lista
;   0xcda9..0xcdab  (2 bytes)
DATA_pListaFondo:
	defb 000h,000h	; cda9

; ----------------------------------------------------------------------
; DATOS pFondoGuardado: Donde se guarda lo siguiente. Nadie mira si pasa de
;   0x4AB0, donde empieza el bufer
;   0xcdab..0xcdad  (2 bytes)
DATA_pFondoGuardado:
	defb 000h,000h	; cdab

; ======================================================================
; CODIGO 0xcdad..0xce8e  (225 bytes)
; ======================================================================


prepara_pantalla:
	call cls		;cdad
	call tabla_medio_byte		;cdb0
	ret			;cdb3
borra_bufer:
	ld hl,04ab0h		;cdb4   ; 104 lineas de 40 bytes
	ld de,04ab1h		;cdb7
	ld bc,0103fh		;cdba
	ld (hl),000h		;cdbd
	ldir		;cdbf
	ret			;cdc1

; ----------------------------------------------------------------------
; Una columna mas: pinta lo que entra por la derecha y corre el bufer entero cuatro puntos a la izquierda
; ----------------------------------------------------------------------
corre_decorado:
	ld hl,(0ce93h)		;cdc2   ; columnaRecorrido
	ld de,003c0h		;cdc5   ; el final
	call compara_hl_de		;cdc8   ; columnaRecorrido con la columna 0x3C0
	ret z			;cdcb   ; si columnaRecorrido es 960
	ld a,(0cd50h)		;cdcc   ; decoradoParado
	or a			;cdcf   ; hay un gigante
	ret nz			;cdd0   ; si decoradoParado no es 0
	push hl			;cdd1
	call decorado_siguiente		;cdd2   ; lo que toca en esta columna
	pop hl			;cdd5
	inc hl			;cdd6   ; una mas
	ld (0ce93h),hl		;cdd7   ; a columnaRecorrido
	ld a,(0ce92h)		;cdda   ; columnasPintadas
	cp 040h		;cddd   ; hasta tener llena la ventana no corre: se va pintando mas a la derecha
	jr z,corre_decorado_ya		;cddf   ; si columnasPintadas es 64
	inc a			;cde1
	ld (0ce92h),a		;cde2   ; a columnasPintadas
	ret			;cde5
corre_decorado_ya:
	call corre_bufer		;cde6
	ret			;cde9
compara_hl_de:
	push hl			;cdea   ; HL menos DE, sin cambiar HL
	and a			;cdeb   ; sin acarreo, para restar
	sbc hl,de		;cdec
	pop hl			;cdee
	ret			;cdef

; ----------------------------------------------------------------------
; La lista de la fase: columna y numero de bloque. Todos se pintan desde la linea 0
; ----------------------------------------------------------------------
decorado_siguiente:
	ld hl,(0ce8fh)		;cdf0   ; pDecorado
	ld e,(hl)			;cdf3   ; en que columna toca
	inc hl			;cdf4
	ld d,(hl)			;cdf5
	inc hl			;cdf6
	ld c,000h		;cdf7   ; siempre desde la linea 0
	ld a,(hl)			;cdf9   ; numero de bloque
	inc hl			;cdfa
	push hl			;cdfb
	ld hl,(0ce93h)		;cdfc   ; columnaRecorrido
	and a			;cdff   ; sin acarreo, para restar
	sbc hl,de		;ce00
	pop hl			;ce02   ; no le toca todavia
	ret nz			;ce03   ; no le toca todavia
	ld (0ce8fh),hl		;ce04   ; a pDecorado
	ld hl,06978h		;ce07   ; bloquesTabla
	add a,a			;ce0a   ; dos bytes por bloque
	call suma_a_hl		;ce0b   ; el dato que toca de bloquesTabla
	ld a,(hl)			;ce0e   ; HL = la palabra que hay ahi
	inc hl			;ce0f
	ld h,(hl)			;ce10
	ld l,a			;ce11   ; su sitio va contado desde 0x3E8 mas alla
	ld de,003e8h		;ce12
	and a			;ce15   ; sin acarreo, para restar
	sbc hl,de		;ce16
	ld b,(hl)			;ce18   ; cuantas piezas tiene
	inc hl			;ce19
	ld a,c			;ce1a
	ld (0ce91h),a		;ce1b   ; a bloqueLinea
decorado_pieza:
	push bc			;ce1e
	ld a,(hl)			;ce1f
decorado_pieza_2:
	inc hl			;ce20
	ld e,(hl)			;ce21   ; columna
	inc hl			;ce22
	ld d,(hl)			;ce23   ; linea
	inc hl			;ce24
	ld c,(hl)			;ce25   ; veces en horizontal
	inc hl			;ce26
	ld b,(hl)			;ce27
	inc hl			;ce28   ; y en vertical
	push hl			;ce29
	push af			;ce2a
	ld a,(0ce92h)		;ce2b   ; columnasPintadas
	add a,e			;ce2e
	ld l,a			;ce2f
	ld a,(0ce91h)		;ce30   ; bloqueLinea
	add a,d			;ce33
	ld h,a			;ce34
	ld a,c			;ce35
	or b			;ce36
	jr z,decorado_pieza_sola		;ce37   ; una sola vez
	pop af			;ce39
	call medidas_pieza		;ce3a   ; lo que avanza por cada repeticion: su ancho y su alto
decorado_repite_v:
	push bc			;ce3d
	push hl			;ce3e
decorado_repite_h:
	push af			;ce3f
	ld (0ccdch),a		;ce40   ; el bit 7 de la pieza: del reves
	and 07fh		;ce43
	push bc			;ce45
	push de			;ce46
	push hl			;ce47
	call pieza_recortada		;ce48
	call pinta_pieza		;ce4b
	pop hl			;ce4e
	pop de			;ce4f
	pop bc			;ce50
	ld a,l			;ce51
	add a,e			;ce52
	ld l,a			;ce53
	pop af			;ce54
	dec c			;ce55
	jr nz,decorado_repite_h		;ce56
	pop hl			;ce58
	push af			;ce59
	ld a,h			;ce5a
	add a,d			;ce5b
	ld h,a			;ce5c
	pop af			;ce5d
	pop bc			;ce5e
	djnz decorado_repite_v		;ce5f
decorado_pieza_sig:
	pop hl			;ce61
	pop bc			;ce62
	djnz decorado_pieza		;ce63
	jr decorado_siguiente		;ce65   ; a decorado_siguiente
decorado_pieza_sola:
	pop af			;ce67
	ld (0ccdch),a		;ce68   ; a espejo
	and 07fh		;ce6b
	call pieza_recortada		;ce6d
	call pinta_pieza		;ce70
	jr decorado_pieza_sig		;ce73
medidas_pieza:
	push af			;ce75   ; D, el alto en lineas; E, el ancho en columnas
	push hl			;ce76
	ld hl,065d6h		;ce77   ; piezasTabla
	call suma_a_hl		;ce7a   ; el dato que toca de piezasTabla
	call suma_a_hl		;ce7d
	ld a,(hl)			;ce80   ; HL = la palabra que hay ahi
	inc hl			;ce81
	ld h,(hl)			;ce82
	ld l,a			;ce83
	ld d,(hl)			;ce84   ; el alto
	inc hl			;ce85
	ld a,(hl)			;ce86   ; el ancho en caracteres
	and 00fh		;ce87
	add a,a			;ce89   ; dos columnas por caracter
	ld e,a			;ce8a
	pop hl			;ce8b
	pop af			;ce8c
	ret			;ce8d

; ----------------------------------------------------------------------
; DATOS restoCuentaSuelo: El contador del suelo de la primera parte. Aqui se
;   escribe y nadie lo lee
;   0xce8e..0xce8f  (1 bytes)
DATA_restoCuentaSuelo:
	defb 000h	; ce8e

; ----------------------------------------------------------------------
; DATOS pDecorado: Por donde va la lista de la fase
;   0xce8f..0xce91  (2 bytes)
DATA_pDecorado:
	defb 000h,000h	; ce8f

; ----------------------------------------------------------------------
; DATOS bloqueLinea: Linea donde se pinta el bloque: siempre 0
;   0xce91..0xce92  (1 bytes)
DATA_bloqueLinea:
	defb 000h	; ce91

; ----------------------------------------------------------------------
; DATOS columnasPintadas: Cuantas hay en el bufer, hasta 64
;   0xce92..0xce93  (1 bytes)
DATA_columnasPintadas:
	defb 000h	; ce92

; ----------------------------------------------------------------------
; DATOS columnaRecorrido: La columna del recorrido que entra por la derecha
;   0xce93..0xce95  (2 bytes)
DATA_columnaRecorrido:
	defb 000h,000h	; ce93

; ======================================================================
; CODIGO 0xce95..0xcf9b  (262 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; Medidas de la pieza A, recortadas a las 104 lineas. Devuelve B, el alto; C, el ancho; DE, sus bytes; y A = 0 si no se ve
; ----------------------------------------------------------------------
pieza_recortada:
	push hl			;ce95
	call pieza		;ce96
	pop hl			;ce99
	ld a,h			;ce9a
	cp 068h		;ce9b
	jr nc,pieza_por_arriba		;ce9d   ; empieza dentro
	add a,b			;ce9f
	cp 068h		;cea0
	ret c			;cea2   ; y acaba dentro
	ld a,068h		;cea3   ; hasta el borde de abajo
	sub h			;cea5
	ld b,a			;cea6
	ret			;cea7
pieza_por_arriba:
	add a,b			;cea8
	cp 068h		;cea9
	jr c,pieza_salta_lineas		;ceab
	xor a			;cead   ; nada
	ret			;ceae
pieza_salta_lineas:
	ld b,a			;ceaf
	ld a,h			;ceb0   ; las lineas que hay que saltar
	neg		;ceb1
	push bc			;ceb3
	push hl			;ceb4
	bit 4,c		;ceb5   ; con mascara, el doble de bytes por linea
	jr z,pieza_salta_lineas_2		;ceb7
	res 4,c		;ceb9
	sla c		;cebb
pieza_salta_lineas_2:
	call multiplica_byte		;cebd
	ld l,a			;cec0
	ld h,000h		;cec1
	add hl,de			;cec3
	ex de,hl			;cec4
	pop hl			;cec5
	pop bc			;cec6
	ld h,000h		;cec7   ; empieza en la linea 0
	ld a,b			;cec9
	ret			;ceca

; ----------------------------------------------------------------------
; Busca la pieza A. Si esta guardada al reves de como hace falta, le da la vuelta en su sitio y lo apunta en el bit 7 del ancho
; ----------------------------------------------------------------------
pieza:
	ld hl,065d6h		;cecb   ; piezasTabla
	call suma_a_hl		;cece   ; el dato que toca de piezasTabla
pieza_2:
	call suma_a_hl		;ced1
	ld a,(hl)			;ced4   ; HL = la palabra que hay ahi
	inc hl			;ced5
	ld h,(hl)			;ced6
	ld l,a			;ced7
	ld b,(hl)			;ced8   ; alto en lineas
	inc hl			;ced9
	ld c,(hl)			;ceda   ; ancho en caracteres; el bit 4 dice que lleva mascara
	ld e,l			;cedb
	ld d,h			;cedc
	inc de			;cedd
	ld a,(0ccdch)		;cede   ; como esta y como se quiere
	xor c			;cee1
	res 7,c		;cee2   ; sin el bit, para quien la pinte
	rla			;cee4
	ret nc			;cee5   ; ya esta bien
	ld a,(hl)			;cee6
	xor 080h		;cee7   ; lo cambia en la propia pieza
	ld (hl),a			;cee9   ; apunta la vuelta
	push bc			;ceea
	push de			;ceeb
	ld a,c			;ceec
	and 00fh		;ceed
	ld c,b			;ceef
	ld b,a			;cef0
	ld (0cf26h),a		;cef1   ; escribe dentro de la instruccion de 0xCF25
	ex de,hl			;cef4
	exx			;cef5
	pop hl			;cef6
	push hl			;cef7
	dec a			;cef8   ; los registros de repuesto llevan la otra punta de la linea
	add a,a			;cef9
	call suma_a_hl		;cefa
	ld d,062h		;cefd   ; la tabla de 0x6200, que da la vuelta a los ocho bits
	exx			;ceff
	ld d,062h		;cf00
	ld a,b			;cf02   ; medio ancho
	srl a		;cf03   ; la mitad, por arriba si es impar
	adc a,000h		;cf05
	ld b,a			;cf07
	ld (0cf24h),a		;cf08   ; escribe dentro de la instruccion de 0xCF23
vuelta_byte:
	ld e,(hl)			;cf0b   ; cambia dos bytes entre si, dados la vuelta: el dibujo
	ld a,(de)			;cf0c
	exx			;cf0d   ; el de la otra punta
	ld e,(hl)			;cf0e
	ld (hl),a			;cf0f   ; cambiados
	ld a,(de)			;cf10
	inc hl			;cf11
	exx			;cf12
	ld (hl),a			;cf13
	inc hl			;cf14   ; y la mascara
	ld e,(hl)			;cf15
	ld a,(de)			;cf16
	exx			;cf17
	ld e,(hl)			;cf18
	ld (hl),a			;cf19
	ld a,(de)			;cf1a
	dec hl			;cf1b
	dec hl			;cf1c
	dec hl			;cf1d
	exx			;cf1e
	ld (hl),a			;cf1f
	inc hl			;cf20
	djnz vuelta_byte		;cf21
vuelta_linea:
	ld b,000h		;cf23   ; los dos numeros los escriben 0xCEEF y 0xCF08
	ld a,000h		;cf25
	push af			;cf27
	sub b			;cf28
	add a,a			;cf29
	call suma_a_hl		;cf2a   ; el principio de la linea siguiente
	pop af			;cf2d
	add a,b			;cf2e
	add a,a			;cf2f
	exx			;cf30
	call suma_a_hl		;cf31
	exx			;cf34
	dec c			;cf35   ; todas las lineas
	jr nz,vuelta_byte		;cf36   ; a vuelta_byte
	pop de			;cf38
	pop bc			;cf39
	ret			;cf3a
suma_a_hl:
	push af			;cf3b   ; conserva A y los indicadores
	call suma_a_hl_2		;cf3c
	pop af			;cf3f
	ret			;cf40
suma_a_hl_2:
	add a,l			;cf41
	ld l,a			;cf42
	ret nc			;cf43
	inc h			;cf44
	ret			;cf45
suma_signo:
	push de			;cf46   ; HL mas A, con signo
	ld e,a			;cf47
	xor a			;cf48
	bit 7,e		;cf49
	jr z,suma_signo_2		;cf4b
	cpl			;cf4d
suma_signo_2:
	ld d,a			;cf4e
	add hl,de			;cf4f
	pop de			;cf50
	ret			;cf51

; ----------------------------------------------------------------------
; H, la linea; L, la columna. Devuelve HL = 0x4AB0 + linea x 40 + columna / 2
; ----------------------------------------------------------------------
sitio_en_bufer:
	push de			;cf52
	ld a,l			;cf53
	srl a		;cf54
	ld l,h			;cf56
	ld h,000h		;cf57
	add hl,hl			;cf59
	add hl,hl			;cf5a
	add hl,hl			;cf5b
	push hl			;cf5c   ; x 8
	add hl,hl			;cf5d
	add hl,hl			;cf5e   ; y x 32
	pop de			;cf5f
	add hl,de			;cf60
	call suma_a_hl		;cf61
	ld de,04ab0h		;cf64   ; el bufer de la ventana
	add hl,de			;cf67
	pop de			;cf68
	ret			;cf69
guarda_rectangulo:
	ld a,0ebh		;cf6a   ; 0xEB, ex de,hl: del bufer al almacen
	jr copia_rectangulo		;cf6c
repone_rectangulo:
	xor a			;cf6e   ; un nop: del almacen al bufer
copia_rectangulo:
	ld (copia_rectangulo_linea),a		;cf6f   ; la primera instruccion de cada linea
	ld (0cfb1h),a		;cf72
	res 4,c		;cf75
	bit 0,l		;cf77   ; en columna impar ocupa un caracter mas
	jr z,copia_rectangulo_2		;cf79
	inc c			;cf7b
copia_rectangulo_2:
	call sitio_en_bufer		;cf7c
	ld a,c			;cf7f
	neg		;cf80
	add a,028h		;cf82
	ld (0cfb0h),a		;cf84   ; el paso a la linea siguiente
	sub 01eh		;cf87   ; 40 menos el ancho, menos 30: los ldi que se saltan
	exx			;cf89
	add a,a			;cf8a
	ld hl,0cf9bh		;cf8b   ; entra en la fila de diez ldi segun el ancho
	call suma_a_hl		;cf8e   ; el dato que toca de copiaLinea
	ld (0cf99h),hl		;cf91   ; escribe dentro de la instruccion de 0xCF98
	exx			;cf94
	ex de,hl			;cf95
	ld c,d			;cf96
copia_rectangulo_linea:
	nop			;cf97   ; la escribe 0xCF6F
	jp 00000h		;cf98   ; BIOS CHKRAM - Tests RAM and sets RAM slot for the system  [alias: STARTUP, RESET, BOOT] | la direccion, 0xCF91

; ----------------------------------------------------------------------
; DATOS copiaLinea: Diez ldi seguidos, sumar el paso, djnz y ret: se entra por
;   el que toca segun el ancho. Es codigo; se llega con el salto de 0xCF98
;   0xcf9b..0xcfba  (31 bytes)
DATA_copiaLinea:
	defb 0edh,0a0h,0edh,0a0h,0edh,0a0h,0edh,0a0h,0edh,0a0h,0edh,0a0h,0edh,0a0h,0edh,0a0h,0edh,0a0h,0edh,0a0h	; cf9b  ....................
	defb 03eh,000h,000h,083h,05fh,030h,001h,014h,010h,0ddh,0c9h	; cfaf  >..._0.....

; ======================================================================
; CODIGO 0xcfba..0xd073  (185 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; Una pieza del decorado, sin mascara: tapa lo que hay
; ----------------------------------------------------------------------
pinta_pieza:
	bit 0,l		;cfba
	jr z,$-78		;cfbc   ; en columna par, copia bytes enteros
	ld a,028h		;cfbe
	sub c			;cfc0
	ld (0cfe4h),a		;cfc1   ; escribe dentro de la instruccion de 0xCFE3
	call sitio_en_bufer		;cfc4
pinta_pieza_medio:
	push bc			;cfc7   ; en columna impar, corrida cuatro puntos
	ld a,c			;cfc8
	ld c,(hl)			;cfc9
pinta_pieza_medio_byte:
	push af			;cfca
	ld a,(de)			;cfcb
	rrca			;cfcc   ; medio byte
	rrca			;cfcd
	rrca			;cfce
	rrca			;cfcf
	ld b,a			;cfd0
	xor c			;cfd1   ; junta la mitad de antes con la de ahora
	and 00fh		;cfd2
	xor c			;cfd4
	ld (hl),a			;cfd5
	inc hl			;cfd6
	inc de			;cfd7
	ld c,b			;cfd8
	pop af			;cfd9
	dec a			;cfda
	jr nz,pinta_pieza_medio_byte		;cfdb
	ld a,c			;cfdd   ; el ultimo medio byte
	xor (hl)			;cfde
	and 0f0h		;cfdf
	xor (hl)			;cfe1
	ld (hl),a			;cfe2
	ld a,000h		;cfe3
	add a,l			;cfe5
	ld l,a			;cfe6
	jr nc,pinta_pieza_medio_sig		;cfe7
	inc h			;cfe9
pinta_pieza_medio_sig:
	pop bc			;cfea
	djnz pinta_pieza_medio		;cfeb
	ret			;cfed

; ----------------------------------------------------------------------
; Las 104 lineas, cuatro puntos a la izquierda: cuarenta rld por linea, desde el final
; ----------------------------------------------------------------------
corre_bufer:
	ld hl,05aefh		;cfee
	ld a,l			;cff1
	ld (0d073h),a		;cff2   ; marca que ha corrido. En la primera parte lo mira el bucle; aqui, nadie
	ld b,068h		;cff5
corre_bufer_linea:
	xor a			;cff7   ; por la derecha entran ceros
	rld		;cff8
	dec hl			;cffa
	rld		;cffb
	dec hl			;cffd
	rld		;cffe
	dec hl			;d000
	rld		;d001
	dec hl			;d003
	rld		;d004
	dec hl			;d006
	rld		;d007
	dec hl			;d009
	rld		;d00a
	dec hl			;d00c
	rld		;d00d
	dec hl			;d00f
	rld		;d010
	dec hl			;d012
	rld		;d013
	dec hl			;d015
	rld		;d016
	dec hl			;d018
	rld		;d019
	dec hl			;d01b
	rld		;d01c
	dec hl			;d01e
	rld		;d01f
	dec hl			;d021
	rld		;d022
	dec hl			;d024
	rld		;d025
	dec hl			;d027
	rld		;d028
	dec hl			;d02a
	rld		;d02b
	dec hl			;d02d
	rld		;d02e
	dec hl			;d030
	rld		;d031
	dec hl			;d033
	rld		;d034
	dec hl			;d036
	rld		;d037
	dec hl			;d039
	rld		;d03a
	dec hl			;d03c
	rld		;d03d
	dec hl			;d03f
	rld		;d040
	dec hl			;d042
	rld		;d043
	dec hl			;d045
	rld		;d046
	dec hl			;d048
	rld		;d049
	dec hl			;d04b
	rld		;d04c
	dec hl			;d04e
	rld		;d04f
	dec hl			;d051
	rld		;d052
	dec hl			;d054
	rld		;d055
	dec hl			;d057
	rld		;d058
	dec hl			;d05a
	rld		;d05b
	dec hl			;d05d
	rld		;d05e
	dec hl			;d060
	rld		;d061
	dec hl			;d063
	rld		;d064
	dec hl			;d066
	rld		;d067
	dec hl			;d069
	rld		;d06a
	dec hl			;d06c
	rld		;d06d
	dec hl			;d06f
	djnz corre_bufer_linea		;d070   ; 104 veces
	ret			;d072

; ----------------------------------------------------------------------
; DATOS haCorrido: Distinto de cero: el decorado ha corrido
;   0xd073..0xd074  (1 bytes)
DATA_haCorrido:
	defb 000h	; d073

; ======================================================================
; CODIGO 0xd074..0xd07d  (9 bytes)
; ======================================================================


espera_fija:
	ld bc,00fa0h		;d074   ; 4.000 vueltas. Aqui el bucle espera al barrido y esta rutina no la llama nadie
espera_fija_bucle:
	dec bc			;d077
	ld a,b			;d078
	or c			;d079
	jr nz,espera_fija_bucle		;d07a
	ret			;d07c

; ----------------------------------------------------------------------
; DATOS pVolcado: Por donde va el volcado
;   0xd07d..0xd07f  (2 bytes)
DATA_pVolcado:
	defb 0b0h,04ah	; d07d

; ======================================================================
; CODIGO 0xd07f..0xd121  (162 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; El bufer a la pantalla: trece filas de 32 caracteres. Los colores no se tocan: en la ventana son siempre gris sobre negro
; ----------------------------------------------------------------------
vuelca:
	ld hl,(0d4b4h)		;d07f   ; pBufPatrones
	ld (0d07dh),hl		;d082   ; a pVolcado
	ld hl,00000h		;d085
	ld a,00dh		;d088   ; trece filas
	ld de,00028h		;d08a   ; 40 bytes de una linea a la de abajo
	halt			;d08d   ; espera a la interrupcion
vuelca_fila:
	push af			;d08e
	push hl			;d08f
	ld a,l			;d090
	di			;d091
	call vuelca_caracteres		;d092
	ld hl,(0d07dh)		;d095   ; pVolcado
	ld bc,00140h		;d098   ; ocho lineas mas abajo
	add hl,bc			;d09b
	ld (0d07dh),hl		;d09c   ; a pVolcado
	pop hl			;d09f
	inc h			;d0a0   ; 256 bytes de VRAM mas alla
	pop af			;d0a1
	dec a			;d0a2
	jr nz,vuelca_fila		;d0a3
	ld de,05b00h		;d0a5   ; y quita de la vista los dos sprites del disparo
	call direccion_vram		;d0a8
	ld a,0d1h		;d0ab
	out (098h),a		;d0ad   ; a la VRAM
	ld de,05b04h		;d0af
	call direccion_vram		;d0b2
	ld a,0d1h		;d0b5
	out (098h),a		;d0b7   ; a la VRAM
	ei			;d0b9
	ret			;d0ba
vuelca_caracteres:
	out (099h),a		;d0bb   ; direccion de escritura
	ld a,h			;d0bd
	or 040h		;d0be
	out (099h),a		;d0c0   ; y el byte alto, o el numero de registro
	ld hl,(0d07dh)		;d0c2   ; pVolcado
	ld b,020h		;d0c5   ; 32 caracteres
vuelca_caracter:
	push hl			;d0c7
	ld a,(hl)			;d0c8   ; ocho lineas
	out (098h),a		;d0c9   ; a la VRAM
	add hl,de			;d0cb
	ld a,(hl)			;d0cc
	out (098h),a		;d0cd   ; a la VRAM
	add hl,de			;d0cf
	ld a,(hl)			;d0d0
	out (098h),a		;d0d1   ; a la VRAM
	add hl,de			;d0d3
	ld a,(hl)			;d0d4
	out (098h),a		;d0d5   ; a la VRAM
	add hl,de			;d0d7
	ld a,(hl)			;d0d8
	out (098h),a		;d0d9   ; a la VRAM
	add hl,de			;d0db
	ld a,(hl)			;d0dc
	out (098h),a		;d0dd   ; a la VRAM
	add hl,de			;d0df
	ld a,(hl)			;d0e0
	out (098h),a		;d0e1   ; a la VRAM
	add hl,de			;d0e3
	ld a,(hl)			;d0e4
	out (098h),a		;d0e5   ; a la VRAM
	pop hl			;d0e7
	inc hl			;d0e8
	djnz vuelca_caracter		;d0e9   ; 32 veces
	ret			;d0eb

; ----------------------------------------------------------------------
; Una pieza con mascara. Lee los bytes con la pila: E, el dibujo; D, la mascara
; ----------------------------------------------------------------------
pinta_pieza_mascara:
	di			;d0ec   ; por eso no puede entrar la interrupcion
	ld (0d121h),sp		;d0ed   ; a pilaGuardada
	res 4,c		;d0f1
	bit 0,l		;d0f3   ; columna par o impar
	jr nz,$+46		;d0f5   ; en columna impar, por 0xD123
	ld a,028h		;d0f7
	sub c			;d0f9
	ld (0d113h),a		;d0fa   ; escribe dentro de la instruccion de 0xD112
	ld a,c			;d0fd
	ld (0d111h),a		;d0fe   ; el ancho, dentro del bucle
	call sitio_en_bufer		;d101
	ex de,hl			;d104
	ld sp,hl			;d105
	ex de,hl			;d106
pinta_mascara_byte:
	pop de			;d107
	ld a,(hl)			;d108
	and d			;d109   ; deja lo que la mascara permite
	or e			;d10a   ; y encima el dibujo
	ld (hl),a			;d10b
	inc hl			;d10c
	dec c			;d10d
	jr nz,pinta_mascara_byte		;d10e
	ld c,000h		;d110
	ld a,000h		;d112
	add a,l			;d114
	ld l,a			;d115
	jr nc,pinta_mascara_sig		;d116
	inc h			;d118
pinta_mascara_sig:
	djnz pinta_mascara_byte		;d119
pinta_mascara_fin:
	ld sp,(0d121h)		;d11b   ; pilaGuardada
	ei			;d11f
	ret			;d120

; ----------------------------------------------------------------------
; DATOS pilaGuardada: La pila del programa mientras se pinta
;   0xd121..0xd123  (2 bytes)
DATA_pilaGuardada:
	defb 000h,000h	; d121

; ======================================================================
; CODIGO 0xd123..0xd1ad  (138 bytes)
; ======================================================================


pinta_mascara_medio:
	ld ix,06300h		;d123   ; la tabla que da la vuelta a los dos medios bytes
	ld a,028h		;d127
	sub c			;d129
	ld (0d161h),a		;d12a   ; escribe dentro de la instruccion de 0xD160
	ld a,c			;d12d
	ld (0d15eh),a		;d12e   ; escribe dentro de la instruccion de 0xD15D
	call sitio_en_bufer		;d131
	ex de,hl			;d134
	ld sp,hl			;d135
	ex de,hl			;d136
	ex af,af'			;d137
	ld a,c			;d138
pinta_mascara_medio_linea:
	ld c,(hl)			;d139
pinta_mascara_medio_byte:
	ex af,af'			;d13a
	pop de			;d13b   ; E, el dibujo; D, la mascara. Cada uno pasa por IXL, el byte bajo de IX
	defb 0ddh,06bh	;ld ixl,e		;d13c
	ld e,(ix+000h)		;d13e   ; el dibujo, con las mitades cambiadas
	defb 0ddh,06ah	;ld ixl,d		;d141
	ld d,(ix+000h)		;d143   ; y la mascara
	ld a,c			;d146
	and d			;d147
	or e			;d148
	xor c			;d149   ; cambia solo el medio byte de la derecha
	and 00fh		;d14a
	xor c			;d14c
	ld (hl),a			;d14d
	inc hl			;d14e
	ld a,(hl)			;d14f
	ld c,a			;d150
	and d			;d151
	or e			;d152
	xor c			;d153
	and 0f0h		;d154   ; y en el siguiente, el de la izquierda
	xor c			;d156
	ld (hl),a			;d157
	ld c,a			;d158
	ex af,af'			;d159
	dec a			;d15a
	jr nz,pinta_mascara_medio_byte		;d15b
	ld a,000h		;d15d
	ex af,af'			;d15f
	ld a,000h		;d160
	add a,l			;d162
	ld l,a			;d163
	jr nc,pinta_mascara_medio_sig		;d164
	inc h			;d166
pinta_mascara_medio_sig:
	ex af,af'			;d167
	djnz pinta_mascara_medio_linea		;d168
	jr $-79		;d16a   ; a pinta_mascara_fin
tabla_medio_byte:
	ld hl,06300h		;d16c   ; en 0x6300, cada byte con sus dos mitades cambiadas
tabla_medio_byte_uno:
	ld a,l			;d16f
	rrca			;d170
	rrca			;d171
	rrca			;d172
	rrca			;d173
	ld (hl),a			;d174
	inc l			;d175
	jr nz,tabla_medio_byte_uno		;d176
	ld hl,06200h		;d178   ; en 0x6200, cada byte con los ocho bits al reves
tabla_espejo:
	xor a			;d17b
	ld e,080h		;d17c   ; el bit que toca poner
	ld b,008h		;d17e   ; ocho bits
tabla_espejo_bit:
	rrc l		;d180
	jr nc,tabla_espejo_sig		;d182
	or e			;d184
tabla_espejo_sig:
	rrc e		;d185
	djnz tabla_espejo_bit		;d187   ; 8 veces
	ld (hl),a			;d189
	inc l			;d18a
	jr nz,tabla_espejo		;d18b
	ret			;d18d

; ----------------------------------------------------------------------
; ===== LOS SONIDOS =====
; No hay musica. La interrupcion lleva dos voces, A y B; cada una lee su lista: registro y valor para el PSG, y lo que hay que esperar.
; ----------------------------------------------------------------------
prepara_sonidos:
	ld hl,0d1bch		;d18e   ; la voz A, callada
	ld (0d1adh),hl		;d191   ; a pVozA
	ld hl,0d1b4h		;d194   ; la B, a poner a cero los tres volumenes
	ld (0d1afh),hl		;d197   ; a pVozB
	xor a			;d19a
	ld (0d1b2h),a		;d19b   ; a esperaVozA
	ld (0d1b3h),a		;d19e   ; a esperaVozB
	ld a,03fh		;d1a1   ; el mezclador
	ld (0d1b1h),a		;d1a3   ; a mezclador
	ld hl,0d1beh		;d1a6   ; la rutina que llama la interrupcion
	ld (0d7cah),hl		;d1a9   ; escribe dentro de la instruccion de 0xD7C9
	ret			;d1ac

; ----------------------------------------------------------------------
; DATOS pVozA: Por donde va la voz A
;   0xd1ad..0xd1af  (2 bytes)
DATA_pVozA:
	defb 000h,000h	; d1ad

; ----------------------------------------------------------------------
; DATOS pVozB: Por donde va la B
;   0xd1af..0xd1b1  (2 bytes)
DATA_pVozB:
	defb 000h,000h	; d1af

; ----------------------------------------------------------------------
; DATOS mezclador: El registro 7 del PSG
;   0xd1b1..0xd1b2  (1 bytes)
DATA_mezclador:
	defb 000h	; d1b1

; ----------------------------------------------------------------------
; DATOS esperaVozA: Cuadros que faltan para seguir con ella
;   0xd1b2..0xd1b3  (1 bytes)
DATA_esperaVozA:
	defb 000h	; d1b2

; ----------------------------------------------------------------------
; DATOS esperaVozB: Lo mismo con la B
;   0xd1b3..0xd1b4  (1 bytes)
DATA_esperaVozB:
	defb 000h	; d1b3

; ----------------------------------------------------------------------
; DATOS sonidoSilencio: Los tres volumenes a cero y el mezclador cerrado. Los
;   dos 0xFF son el sonido acabado
;   0xd1b4..0xd1be  (10 bytes)
DATA_sonidoSilencio:
	defb 008h,000h,009h,000h,00ah,000h,007h,03fh,0ffh,0ffh	; d1b4  .......?..

; ======================================================================
; CODIGO 0xd1be..0xd2c3  (261 bytes)
; ======================================================================


sonidos_cuadro:
	ld hl,(0d1adh)		;d1be   ; la voz A
	ld a,(0d1b2h)		;d1c1   ; esperaVozA
	or a			;d1c4
	jr z,voz_a		;d1c5   ; si esperaVozA es 0
	dec a			;d1c7
	ld (0d1b2h),a		;d1c8   ; a esperaVozA
	jr voz_b		;d1cb
voz_a:
	ld a,(hl)			;d1cd
	inc a			;d1ce   ; 0xFF: acabada
	jr z,voz_b		;d1cf
	call registros_psg		;d1d1
	inc a			;d1d4   ; un 0xFF detras de los registros acaba
	jr z,voz_b		;d1d5
	dec a			;d1d7
	rla			;d1d8   ; bit 7: el byte siguiente son los cuadros de espera
	jr nc,voz_a_pausa		;d1d9
	ld a,(hl)			;d1db
	inc hl			;d1dc
	ld (0d1b2h),a		;d1dd   ; a esperaVozA
	jr voz_b		;d1e0
voz_a_pausa:
	rla			;d1e2   ; bit 6: una espera aqui mismo, sin salir. Ningun sonido la usa
	jr nc,voz_b		;d1e3
	ld e,(hl)			;d1e5
	inc hl			;d1e6
	ld d,(hl)			;d1e7
	inc hl			;d1e8
voz_a_pausa_bucle:
	dec de			;d1e9
	ld a,e			;d1ea
	or d			;d1eb
	jr nz,voz_a_pausa_bucle		;d1ec
voz_b:
	ld (0d1adh),hl		;d1ee   ; a pVozA
	ld hl,(0d1afh)		;d1f1   ; y la voz B, igual
	ld a,(0d1b3h)		;d1f4   ; esperaVozB
	or a			;d1f7
	jr z,voz_b_lee		;d1f8   ; si esperaVozB es 0
	dec a			;d1fa
	ld (0d1b3h),a		;d1fb   ; a esperaVozB
	jr voz_b_fin		;d1fe
voz_b_lee:
	ld a,(hl)			;d200
	inc a			;d201   ; 0xFF: acabada
	jr z,voz_b_fin		;d202
	call registros_psg		;d204
	inc a			;d207
	jr z,voz_b_fin		;d208
	dec a			;d20a
	rla			;d20b
	jr nc,voz_b_pausa		;d20c
	ld a,(hl)			;d20e
	inc hl			;d20f
	ld (0d1b3h),a		;d210   ; a esperaVozB
	jr voz_b_fin		;d213
voz_b_pausa:
	rla			;d215
	jr nc,voz_b_fin		;d216
	ld e,(hl)			;d218
	inc hl			;d219
	ld d,(hl)			;d21a
	inc hl			;d21b
voz_b_pausa_bucle:
	dec de			;d21c
	ld a,e			;d21d
	or d			;d21e
	jr nz,voz_b_pausa_bucle		;d21f
voz_b_fin:
	ld (0d1afh),hl		;d221   ; a pVozB
	ret			;d224

; ----------------------------------------------------------------------
; Los pares de registro y valor, hasta un numero de 16 en adelante
; ----------------------------------------------------------------------
registros_psg:
	ld a,(hl)			;d225
	inc hl			;d226
	cp 010h		;d227
	ret nc			;d229
	cp 00fh		;d22a   ; el 15 es el mezclador: lo que se conserva y lo que se pone
	ld c,(hl)			;d22c
	inc hl			;d22d
	jr nz,registro_psg		;d22e
	ld b,(hl)			;d230
	inc hl			;d231
	ld a,(0d1b1h)		;d232   ; mezclador
	and c			;d235
	or b			;d236
	ld (0d1b1h),a		;d237   ; a mezclador
	ld c,a			;d23a
	ld a,007h		;d23b
registro_psg:
	ld e,c			;d23d
	call 00093h		;d23e   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	di			;d241
	jr registros_psg		;d242

; ----------------------------------------------------------------------
; ===== EL MISIL DEL ROBOT =====
; Vuela recto unas vueltas y se parte: una mitad sigue y la otra cae
; ----------------------------------------------------------------------
misil:
	ld a,(0be8eh)		;d244   ; misilVuelo
	cp 0ffh		;d247   ; no hay
	ret z			;d249   ; si misilVuelo es 255
	bit 7,a		;d24a   ; ya se ha partido
	jr nz,misil_partido		;d24c   ; si el bit 7 de misilVuelo es 1
	dec a			;d24e   ; una vuelta menos
	jr nz,misil_vuela		;d24f   ; si misilVuelo - 1 no es 0
	or 080h		;d251   ; se acabo el vuelo
misil_vuela:
	ld (0be8eh),a		;d253   ; a misilVuelo
	ld de,(0be91h)		;d256   ; misilSitio2
	ld a,03eh		;d25a   ; la figura 62
	call dibuja_figura		;d25c   ; la figura 62
	dec e			;d25f   ; dos columnas a la izquierda
	dec e			;d260   ; y otra
	ld (0be91h),de		;d261   ; a misilSitio2
	ld (0be8fh),de		;d265   ; a misilSitio
	ret			;d269
misil_partido:
	ld hl,0be93h		;d26a   ; cae cada vez mas deprisa
	inc (hl)			;d26d
	ld hl,0d2c3h		;d26e   ; misilFiguras
	and 07fh		;d271   ; las ocho figuras
	call suma_a_hl		;d273   ; la figura que toca
	ld a,(hl)			;d276
	ld de,(0be8fh)		;d277   ; misilSitio
	call dibuja_figura		;d27b   ; la mitad que sigue
	dec e			;d27e
	dec e			;d27f
	ld (0be8fh),de		;d280   ; a misilSitio
	ld de,(0be91h)		;d284   ; misilSitio2
	ld a,(0be93h)		;d288   ; misilCae
	add a,d			;d28b   ; baja
	ld d,a			;d28c
	ld a,03eh		;d28d   ; la que cae
	call dibuja_figura		;d28f   ; la figura 62
	dec e			;d292
	dec e			;d293
	ld (0be91h),de		;d294   ; a misilSitio2
	ld a,(0be8eh)		;d298   ; misilVuelo
	inc a			;d29b   ; a las ocho vueltas
	bit 3,a		;d29c   ; estalla
	jr nz,misil_estalla		;d29e   ; si el bit 3 de misilVuelo + 1 es 1
	ld (0be8eh),a		;d2a0   ; a misilVuelo
	ret			;d2a3
misil_estalla:
	ld a,0ffh		;d2a4
	ld (0be8eh),a		;d2a6   ; a misilVuelo
	ld de,(0be8fh)		;d2a9   ; misilSitio
	ld hl,0d45ah		;d2ad   ; dos explosiones donde esta la que sigue
	call varias_explosiones		;d2b0   ; explosionesDos
	ld a,(0b954h)		;d2b3   ; a menos de diez columnas de alli
	ld c,a			;d2b6
	ld a,(0be8fh)		;d2b7   ; misilSitio
	sub c			;d2ba   ; lo que los separa
	add a,002h		;d2bb
	cp 00ah		;d2bd
	ret nc			;d2bf   ; si misilSitio - columnaVentana + 2 >= 10
	jp pierde_vida		;d2c0   ; mata

; ----------------------------------------------------------------------
; DATOS misilFiguras: Las ocho figuras del misil partido
;   0xd2c3..0xd2cb  (8 bytes)
DATA_misilFiguras:
	defb 03ah,03ah,03bh,03ch,03bh,03ah,03dh,03dh	; d2c3  ::;<;:==

; ======================================================================
; CODIGO 0xd2cb..0xd318  (77 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL MONTACARGAS =====
; Al acabar la fase 2 (columna 0x274) y la 3 (0x3B4) el protagonista baja en una plataforma; la fase 3 empieza bajando del techo
; ----------------------------------------------------------------------
montacargas_mira:
	ld a,(0d318h)		;d2cb   ; montacargas
	or a			;d2ce
	ret nz			;d2cf   ; ya va en el
	ld hl,(0ce93h)		;d2d0   ; columnaRecorrido
	ld de,003b4h		;d2d3   ; cerca del final de la fase 3
	call compara_hl_de		;d2d6   ; columnaRecorrido con la columna 0x3B4
	jr c,montacargas_coge		;d2d9   ; si columnaRecorrido < 948
	call columna_en_ventana		;d2db   ; la pieza 0x8C, el suelo, tapa el hueco. Sin decir si va del reves: queda como la ultima figura pintada
	ld l,e			;d2de   ; linea 88
	ld h,058h		;d2df
	ld a,08ch		;d2e1
	call pieza_recortada		;d2e3   ; la pieza 140
	call guarda_fondo		;d2e6
	call pinta_pieza_mascara		;d2e9
montacargas_coge:
	ld hl,(0b951h)		;d2ec   ; columnaProta
	ld de,00274h		;d2ef   ; el de la fase 2
	call compara_hl_de		;d2f2   ; columnaProta con la columna 0x274
	jr z,montacargas_empieza		;d2f5   ; si columnaProta es 628
	ld de,003b4h		;d2f7   ; el de la fase 3
	call compara_hl_de		;d2fa   ; columnaProta con la columna 0x3B4
	ret nz			;d2fd   ; si columnaProta no es 948
montacargas_empieza:
	ld a,001h		;d2fe
	ld (0d318h),a		;d300   ; a montacargas
	ld a,00fh		;d303   ; quince vueltas parado
	ld (0d31ah),a		;d305   ; a montacargasEspera
	ld a,02ch		;d308   ; desde la linea 44
	ld (0d319h),a		;d30a   ; a montacargasLinea
	xor a			;d30d
	ld (0b953h),a		;d30e   ; a bajando
	ld hl,0d1beh		;d311   ; sin disparo
	ld (0d7cah),hl		;d314   ; escribe dentro de la instruccion de 0xD7C9
	ret			;d317

; ----------------------------------------------------------------------
; DATOS montacargas: Con 1, el protagonista va en el
;   0xd318..0xd319  (1 bytes)
DATA_montacargas:
	defb 000h	; d318

; ----------------------------------------------------------------------
; DATOS montacargasLinea: Por donde va
;   0xd319..0xd31a  (1 bytes)
DATA_montacargasLinea:
	defb 000h	; d319

; ----------------------------------------------------------------------
; DATOS montacargasEspera: Vueltas que faltan para que se mueva
;   0xd31a..0xd31b  (1 bytes)
DATA_montacargasEspera:
	defb 000h	; d31a

; ======================================================================
; CODIGO 0xd31b..0xd3a8  (141 bytes)
; ======================================================================


montacargas_mueve:
	ld de,(0b951h)		;d31b   ; columnaProta
	call columna_en_ventana		;d31f   ; donde cae en la ventana columnaProta
	ld d,058h		;d322   ; el hueco, la figura 63
	ld a,03fh		;d324   ; la figura 63
	call dibuja_figura		;d326   ; la figura 63
	ld a,(0d319h)		;d329   ; montacargasLinea
	ld d,a			;d32c
	ld a,040h		;d32d   ; el protagonista de frente en la plataforma, la figura 64
	call dibuja_figura		;d32f   ; la figura 64
	ld a,(0b951h)		;d332   ; columnaProta
	cp 074h		;d335
	ld a,041h		;d337   ; en la fase 2, la 65
	jr z,montacargas_suelo		;d339   ; y el suelo de delante, la 65
	sub 002h		;d33b   ; en la 3, otra vez la 63
montacargas_suelo:
	ld d,060h		;d33d
	call dibuja_figura		;d33f
	ld a,(0d31ah)		;d342   ; montacargasEspera
	or a			;d345   ; parado todavia
	jr z,montacargas_baja		;d346   ; si montacargasEspera es 0
	dec a			;d348
	ld (0d31ah),a		;d349   ; a montacargasEspera
	ret			;d34c
montacargas_baja:
	ld a,(0b953h)		;d34d   ; bajando
	or a			;d350   ; ha llegado: a salir
	jr nz,montacargas_sale		;d351   ; si bajando no es 0
	ld a,(0d319h)		;d353   ; montacargasLinea
	add a,002h		;d356   ; dos lineas mas abajo
	ld (0d319h),a		;d358   ; a montacargasLinea
	cp 060h		;d35b   ; ya no se le ve
	jr z,montacargas_abajo		;d35d   ; si montacargasLinea + 2 es 96
	cp 02ch		;d35f   ; a la altura del suelo: es el de la entrada en la fase 3
	ret nz			;d361   ; si montacargasLinea + 2 no es 44
	ld a,00fh		;d362
	ld (0d31ah),a		;d364   ; a montacargasEspera
	ld a,02ch		;d367   ; 44
	ld (0b953h),a		;d369   ; sale bajando desde la linea 44
	ret			;d36c
montacargas_sale:
	xor a			;d36d   ; el disparo, otra vez
	ld (0d318h),a		;d36e   ; a montacargas
	ld hl,0b772h		;d371
	ld (0d7cah),hl		;d374   ; escribe dentro de la instruccion de 0xD7C9
	ld hl,(0b951h)		;d377   ; tres columnas mas alla
	inc hl			;d37a
	inc hl			;d37b
	inc hl			;d37c
	ld (0b951h),hl		;d37d   ; a columnaProta
	ret			;d380
montacargas_abajo:
	ld a,(0b952h)		;d381
	cp 002h		;d384   ; en que fase esta
	jr z,montacargas_fase3		;d386
	ld hl,003bdh		;d388   ; en la 3: lo deja en la 0x3C0, y el bucle da por acabado el recorrido
	ld (0b951h),hl		;d38b   ; a columnaProta
	jr montacargas_sale		;d38e
montacargas_fase3:
	ld hl,00288h		;d390   ; a la fase 3
	ld (0b951h),hl		;d393   ; a columnaProta
	ld hl,00280h		;d396   ; 640: el principio de la fase 3
	ld (0ce93h),hl		;d399   ; a columnaRecorrido
	call prepara_fase		;d39c   ; con sus enemigos y su decorado
	call vacia_lista		;d39f
	ld a,0d4h		;d3a2   ; entra por encima del techo: linea -44
	ld (0d319h),a		;d3a4   ; a montacargasLinea
	ret			;d3a7

; ----------------------------------------------------------------------
; DATOS bolaCuenta: Vueltas que le quedan a la bola; 0, no hay
;   0xd3a8..0xd3a9  (1 bytes)
DATA_bolaCuenta:
	defb 000h	; d3a8

; ----------------------------------------------------------------------
; DATOS bolaColumna: Su columna en el recorrido
;   0xd3a9..0xd3ab  (2 bytes)
DATA_bolaColumna:
	defb 000h,000h	; d3a9

; ----------------------------------------------------------------------
; DATOS bolaLinea: Su linea
;   0xd3ab..0xd3ac  (1 bytes)
DATA_bolaLinea:
	defb 000h	; d3ab

; ----------------------------------------------------------------------
; DATOS bolaAvance: Lo que avanza por vuelta: 1 o -1
;   0xd3ac..0xd3ad  (1 bytes)
DATA_bolaAvance:
	defb 000h	; d3ac

; ----------------------------------------------------------------------
; DATOS bolaCae: Lo que baja por vuelta
;   0xd3ad..0xd3ae  (1 bytes)
DATA_bolaCae:
	defb 000h	; d3ad

; ----------------------------------------------------------------------
; DATOS bolaFiguras: Cuatro girando y ocho, de cada una dos veces, antes de
;   estallar
;   0xd3ae..0xd3ba  (12 bytes)
DATA_bolaFiguras:
	defb 045h,044h,043h,042h,049h,048h,049h,048h,049h,048h,047h,046h	; d3ae  EDCBIHIHIHGF

; ======================================================================
; CODIGO 0xd3ba..0xd45a  (160 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA BOLA QUE PERSIGUE =====
; ----------------------------------------------------------------------
bola:
	ld a,(0d3a8h)		;d3ba   ; bolaCuenta
	or a			;d3bd
	ret z			;d3be   ; no hay
	push af			;d3bf
	and 003h		;d3c0   ; la cuenta, de cuatro en cuatro
	ld c,a			;d3c2
	pop af			;d3c3
	srl a		;d3c4
	srl a		;d3c6
	cp 002h		;d3c8   ; las ocho ultimas vueltas
	jr nc,bola_vuela		;d3ca
	inc a			;d3cc   ; las otras figuras
	rlca			;d3cd   ; por cuatro, mas los dos bits de abajo
	rlca			;d3ce
	or c			;d3cf
	ld c,a			;d3d0
	ld a,(0d3abh)		;d3d1   ; bolaLinea
	add a,002h		;d3d4   ; cae dos lineas por vuelta sin moverse de columna
	ld (0d3abh),a		;d3d6   ; a bolaLinea
	jr bola_pinta		;d3d9   ; a bola_pinta
bola_vuela:
	ld hl,(0d3a9h)		;d3db   ; bolaColumna
	ld a,(0d3adh)		;d3de   ; bolaCae
	ld d,a			;d3e1
	ld a,(0d3abh)		;d3e2   ; bolaLinea
	add a,d			;d3e5   ; baja, o sube al principio
	ld (0d3abh),a		;d3e6   ; a bolaLinea
	ld a,(0d3a8h)		;d3e9   ; bolaCuenta
	push af			;d3ec
	rrca			;d3ed   ; una vuelta de cada dos
	jr c,bola_cae		;d3ee
	ld a,(0d3ach)		;d3f0   ; bolaAvance
	call suma_signo		;d3f3   ; avanza
	ld de,(0b951h)		;d3f6   ; columnaProta
	inc de			;d3fa
	inc de			;d3fb
	inc de			;d3fc
	call compara_hl_de		;d3fd   ; y se corrige hacia el protagonista
	ld a,001h		;d400
	jr c,bola_corrige		;d402
	neg		;d404   ; una columna a la izquierda
bola_corrige:
	call suma_signo		;d406
bola_cae:
	pop af			;d409
	and 003h		;d40a
	jr nz,bola_guarda		;d40c
	ld a,(0d3adh)		;d40e   ; cada cuatro vueltas cae una linea mas deprisa
	inc a			;d411   ; un poco mas
	ld (0d3adh),a		;d412   ; a bolaCae
bola_guarda:
	ld (0d3a9h),hl		;d415   ; a bolaColumna
bola_pinta:
	ld a,c			;d418
	ld hl,0d3aeh		;d419   ; bolaFiguras
	call suma_a_hl		;d41c   ; el dato que toca de bolaFiguras
	ld a,(hl)			;d41f
	push af			;d420
	ld de,(0d3a9h)		;d421   ; bolaColumna
	call columna_en_ventana		;d425   ; donde cae en la ventana bolaColumna
	ld a,(0d3abh)		;d428   ; bolaLinea
	ld d,a			;d42b
	pop af			;d42c
	call dibuja_figura		;d42d
	ld a,(0d3a8h)		;d430   ; bolaCuenta
	dec a			;d433   ; una vuelta menos
	ld (0d3a8h),a		;d434   ; a bolaCuenta
	cp 005h		;d437   ; suena cuando le quedan cinco
	jr z,bola_suena		;d439   ; si bolaCuenta - 1 es 5
	cp 003h		;d43b   ; y tres
	jr z,bola_suena		;d43d   ; si bolaCuenta - 1 es 3
	or a			;d43f
	ret nz			;d440   ; si bolaCuenta - 1 no es 0
	ld hl,0d45ah		;d441   ; dos explosiones
	call varias_explosiones		;d444   ; explosionesDos
	ld a,(0b954h)		;d447   ; a menos de once columnas
	sub e			;d44a
	neg		;d44b   ; a cuanto esta
	add a,002h		;d44d
	cp 00bh		;d44f
	ret nc			;d451
	jp pierde_vida		;d452   ; mata
bola_suena:
	ld a,002h		;d455   ; el sonido de la bola
	jp toca_sonido		;d457

; ----------------------------------------------------------------------
; DATOS explosionesDos: Dos explosiones: las de la bola y el misil
;   0xd45a..0xd461  (7 bytes)
DATA_explosionesDos:
	defb 002h	; d45a
	defb 000h,000h,004h	; d45b
	defb 000h,0fah,001h	; d45e

; ======================================================================
; CODIGO 0xd461..0xd4af  (78 bytes)
; ======================================================================


suelta_bola:
	ld a,(0d3a8h)		;d461   ; bolaCuenta
	or a			;d464   ; ya hay una
	ret nz			;d465   ; si bolaCuenta no es 0
	ld hl,(0ce93h)		;d466   ; columnaRecorrido
	ld de,00280h		;d469
	call compara_hl_de		;d46c   ; solo en las fases 1 y 2
	ret nc			;d46f   ; si columnaRecorrido >= 640
	ld a,(ix+008h)		;d470
	ld d,a			;d473
	cp 010h		;d474   ; no muy arriba
	ret c			;d476   ; si su altura < 16
	ld a,(ix+007h)		;d477
	ld e,a			;d47a
	cp 00ah		;d47b   ; y cerca de los bordes: columnas 10 a 15
	ret c			;d47d   ; si su columna en la ventana < 10
	cp 036h		;d47e
	ret nc			;d480   ; si su columna en la ventana >= 54
	cp 010h		;d481
	ld a,001h		;d483
	jr c,suelta_bola_ya		;d485   ; si su columna en la ventana < 16
	ld a,e			;d487
	cp 030h		;d488   ; o 48 a 53
	ret c			;d48a   ; hasta la 47 no la suelta
	ld a,0ffh		;d48b   ; hacia el centro
suelta_bola_ya:
	ld (0d3ach),a		;d48d   ; a bolaAvance
	ld a,0fch		;d490   ; sale hacia arriba, cuatro lineas por vuelta
	ld (0d3adh),a		;d492   ; a bolaCae
	ld a,d			;d495   ; cuatro lineas por debajo del platillo
	add a,004h		;d496   ; y cuatro mas abajo
	ld (0d3abh),a		;d498   ; a bolaLinea
	call su_columna		;d49b
	ld (0d3a9h),de		;d49e   ; a bolaColumna
	ld a,02ah		;d4a2   ; 42 vueltas
	ld (0d3a8h),a		;d4a4   ; a bolaCuenta
	ret			;d4a7
calla:
	ld hl,0d7dbh		;d4a8
	ld (0d7cah),hl		;d4ab   ; escribe dentro de la instruccion de 0xD7C9
	ret			;d4ae

; ----------------------------------------------------------------------
; DATOS modoNumero: Los ceros de delante de los numeros: 0, no salen; 1,
;   salen; 2, espacios
;   0xd4af..0xd4b0  (1 bytes)
DATA_modoNumero:
	defb 000h	; d4af

; ----------------------------------------------------------------------
; DATOS modoHexa: Con algo distinto de 0, en hexadecimal
;   0xd4b0..0xd4b1  (1 bytes)
DATA_modoHexa:
	defb 000h	; d4b0

; ----------------------------------------------------------------------
; DATOS anchoTab: Columnas del tabulador
;   0xd4b1..0xd4b2  (1 bytes)
DATA_anchoTab:
	defb 008h	; d4b1

; ----------------------------------------------------------------------
; DATOS aPantalla: 0: las letras y las piezas van a la pantalla; 1: al bufer
;   0xd4b2..0xd4b3  (1 bytes)
DATA_aPantalla:
	defb 000h	; d4b2

; ----------------------------------------------------------------------
; DATOS anchoBufer: Columnas del bufer o de la pantalla
;   0xd4b3..0xd4b4  (1 bytes)
DATA_anchoBufer:
	defb 020h	; d4b3

; ----------------------------------------------------------------------
; DATOS pBufPatrones: El bufer de la ventana, 0x4AB0
;   0xd4b4..0xd4b6  (2 bytes)
DATA_pBufPatrones:
	defb 0b0h,04ah	; d4b4

; ----------------------------------------------------------------------
; DATOS pBufColores: Bufer de colores. No hay
;   0xd4b6..0xd4b8  (2 bytes)
DATA_pBufColores:
	defb 000h,000h	; d4b6

; ----------------------------------------------------------------------
; DATOS pColorAqui: El color de la ultima direccion calculada
;   0xd4b8..0xd4ba  (2 bytes)
DATA_pColorAqui:
	defb 000h,000h	; d4b8

; ----------------------------------------------------------------------
; DATOS colorLetras: Color de las letras, uno por linea: rojos y rosas
;   alrededor de una linea gris
;   0xd4ba..0xd4c2  (8 bytes)
DATA_colorLetras:
	defb 061h,081h,091h,0e1h,091h,081h,061h,0f1h	; d4ba  a.....a.

; ----------------------------------------------------------------------
; DATOS registrosVDP: Los ocho registros del VDP: SCREEN 2, sprites de 8 x 8
;   0xd4c2..0xd4ca  (8 bytes)
DATA_registrosVDP:
	defb 002h,0e0h,006h,0ffh,003h,036h,007h,001h	; d4c2  .....6..

; ----------------------------------------------------------------------
; DATOS pLetras: Donde empieza la letra: 0x59F0
;   0xd4ca..0xd4cc  (2 bytes)
DATA_pLetras:
	defb 0f0h,059h	; d4ca

; ----------------------------------------------------------------------
; DATOS pCodigos: La tabla de teclas a letras
;   0xd4cc..0xd4ce  (2 bytes)
DATA_pCodigos:
	defb 0ceh,0d4h	; d4cc

; ----------------------------------------------------------------------
; DATOS codigosTeclas: Que letra da cada tecla, por fila y bit
;   0xd4ce..0xd516  (72 bytes)
DATA_codigosTeclas:
	defb 030h,031h,032h,033h,034h,035h,036h,037h	; d4ce  01234567
	defb 038h,039h,02dh,03dh,05ch,028h,029h,03ah	; d4d6  89-=\():
	defb 02ch,03bh,02ch,026h,02fh,040h,041h,042h	; d4de  ,;,&/@AB
	defb 043h,044h,045h,046h,047h,048h,049h,04ah	; d4e6  CDEFGHIJ
	defb 04bh,04ch,04dh,04eh,04fh,050h,051h,052h	; d4ee  KLMNOPQR
	defb 053h,054h,055h,056h,057h,058h,059h,05ah	; d4f6  STUVWXYZ
	defb 001h,002h,003h,004h,006h,031h,032h,033h	; d4fe  .....123
	defb 034h,035h,008h,009h,00ah,010h,00bh,00dh	; d506  45......
	defb 020h,014h,015h,016h,010h,002h,001h,009h	; d50e   .......

; ----------------------------------------------------------------------
; DATOS bitsPalanca: Que bit se apaga por cada direccion de la palanca
;   0xd516..0xd51f  (9 bytes)
DATA_bitsPalanca:
	defb 0ffh,0dfh,05fh,07fh,03fh,0bfh,0afh,0efh,0cfh	; d516  .._.?....

; ----------------------------------------------------------------------
; DATOS ranuraROM: Ranura de la ROM, ranura de la RAM, contadores de la
;   busqueda y la pila de antes
;   0xd51f..0xd527  (8 bytes)
DATA_ranuraROM:
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; d51f  ........

; ----------------------------------------------------------------------
; DATOS firmaRAM: Los siete bytes DiNaMiC, con los que se prueba si hay RAM en
;   la pagina 1; detras, el mensaje Insuficiente Ram+
;   0xd527..0xd53f  (24 bytes)
DATA_firmaRAM:
	defb 044h,069h,04eh,061h,04dh,069h,043h,049h,06eh,073h,075h,066h,069h,063h,069h,065h	; d527  DiNaMiCInsuficie
	defb 06eh,074h,065h,020h,052h,061h,06dh,02bh	; d537  nte Ram+

; ======================================================================
; CODIGO 0xd53f..0xdcf0  (1969 bytes)
; ======================================================================


borra_pieza:
	ld a,(0d4b2h)		;d53f   ; a la pantalla o al bufer? Nadie la llama
	or a			;d542
	jp nz,llena_pieza_bufer		;d543   ; si aPantalla no es 0
	ld hl,0003eh		;d546   ; 0x3E, ld a,n: con el 0 que va detras, ceros
	jr pinta_pieza_vram_2		;d549
pinta_pieza_lib:
	ld a,(0d4b2h)		;d54b   ; a la pantalla o al bufer?
	or a			;d54e
	jp nz,pinta_pieza_bufer		;d54f   ; si aPantalla no es 0
	ld hl,0007eh		;d552   ; ld a,(hl): byte a byte

; ----------------------------------------------------------------------
; A la pantalla: por caracteres, y luego los colores con el mismo bucle cambiando su primera instruccion
; ----------------------------------------------------------------------
pinta_pieza_vram_2:
	ld (pinta_pieza_byte),hl		;d555   ; la instruccion de 0xD5B0
	ld a,(0f976h)		;d558   ; el salto cae en la rutina de la pantalla
	rlca			;d55b
	rlca			;d55c
	rlca			;d55d   ; x 8
	ld l,a			;d55e
	ld a,(0f975h)		;d55f   ; linea / 8 es el byte alto
	srl a		;d562
	srl a		;d564
	srl a		;d566   ; linea / 8
	or 040h		;d568   ; bit 6: escribir
	ld h,a			;d56a
	ld de,(0f97fh)		;d56b   ; ancho x 8, para el paso
	ld a,e			;d56f
	cp 020h		;d570
	jr nz,pinta_pieza_paso		;d572   ; ancho 32: la fila entera
	ld a,001h		;d574
	ld (0d5c2h),a		;d576   ; escribe dentro de la instruccion de 0xD5C0
	xor a			;d579
pinta_pieza_paso:
	rlca			;d57a
	rlca			;d57b
	rlca			;d57c   ; x 8
	ld (0d5c1h),a		;d57d   ; escribe dentro de la instruccion de 0xD5C0
	push hl			;d580
	call pinta_pieza_filas		;d581   ; los patrones
	ld a,(0d4bah)		;d584   ; y ahora los colores: ld a,color
	ld h,a			;d587
	ld l,03eh		;d588
	ld (pinta_pieza_byte),hl		;d58a   ; escribe dentro de la instruccion de 0xD5B0
	pop hl			;d58d   ; la misma direccion
	ld a,h			;d58e
	or 020h		;d58f   ; 0x2000 mas arriba
	ld h,a			;d591
pinta_pieza_filas:
	ld a,(0f97dh)		;d592   ; lineas / 8
	srl a		;d595
	srl a		;d597
	srl a		;d599
	ld b,a			;d59b
pinta_pieza_fila:
	push bc			;d59c
	push hl			;d59d
	ld a,l			;d59e   ; direccion de la VRAM
	di			;d59f   ; que no entre la interrupcion a medias
	out (099h),a		;d5a0   ; al VDP: el byte bajo de la direccion, o el valor
	ld a,h			;d5a2
	out (099h),a		;d5a3   ; direccion
	ld hl,(0f977h)		;d5a5   ; el puntero
	ld a,(0f97fh)		;d5a8   ; el ancho
	ld b,a			;d5ab
pinta_pieza_caracter:
	push bc			;d5ac
	push hl			;d5ad
	ld b,008h		;d5ae   ; ocho lineas
pinta_pieza_byte:
	ld a,(hl)			;d5b0   ; la cambian 0xD555 y 0xD58A
	nop			;d5b1
	di			;d5b2
	out (098h),a		;d5b3   ; a la VRAM
	add hl,de			;d5b5
	djnz pinta_pieza_byte		;d5b6   ; 8 veces
	pop hl			;d5b8
	inc hl			;d5b9
	pop bc			;d5ba
	djnz pinta_pieza_caracter		;d5bb
	ld hl,(0f977h)		;d5bd   ; el puntero
	ld bc,00000h		;d5c0   ; 7 x ancho; lo escribe 0xD57D
	add hl,bc			;d5c3   ; a la fila siguiente de la pieza
	ld (0f977h),hl		;d5c4   ; a el puntero
	pop hl			;d5c7
	inc h			;d5c8   ; una fila mas
	pop bc			;d5c9
	djnz pinta_pieza_fila		;d5ca   ; todas las filas
	ret			;d5cc
llena_pieza_bufer:
	ld hl,borra_linea		;d5cd   ; llenando con ceros: 0xD612
	jr pinta_pieza_bufer_2		;d5d0
pinta_pieza_bufer:
	ld hl,copia_linea		;d5d2   ; copiando: 0xD60A
pinta_pieza_bufer_2:
	ld (0d5ffh),hl		;d5d5   ; la rutina de copiar una linea
	ld a,(0f97fh)		;d5d8   ; ancho
	ld (0d5fdh),a		;d5db   ; escribe dentro de la instruccion de 0xD5FC
	ld b,a			;d5de
	ld a,(0d4b3h)		;d5df   ; 30 menos el ancho: el paso
	sub b			;d5e2
	ld (0d602h),a		;d5e3   ; escribe dentro de la instruccion de 0xD601
	ld (0d637h),a		;d5e6   ; escribe dentro de la instruccion de 0xD636
	ld a,(0f976h)		;d5e9   ; columna
	ld e,a			;d5ec
	ld a,(0f975h)		;d5ed   ; el valor (o la columna)
	call direccion		;d5f0   ; HL = direccion en el bufer
	ld de,(0f977h)		;d5f3   ; el puntero
	ld a,(0f97dh)		;d5f7   ; el alto
	ld b,a			;d5fa
pinta_pieza_linea:
	push bc			;d5fb
	ld b,004h		;d5fc   ; el ancho lo escribe 0xD5DB
	call copia_linea		;d5fe   ; copia una linea (0xD60A) o la borra (0xD612)
	ld bc,00000h		;d601
	add hl,bc			;d604
	pop bc			;d605
	djnz pinta_pieza_linea		;d606   ; todas las lineas
	jr pinta_pieza_colores		;d608   ; al acabar, los colores (0xD618)
copia_linea:
	ld a,(de)			;d60a
	nop			;d60b   ; un nop: el sitio justo para un and, or o xor (hl)
	ld (hl),a			;d60c   ; al bufer
	inc de			;d60d
	inc hl			;d60e
	djnz copia_linea		;d60f
	ret			;d611
borra_linea:
	ld (hl),000h		;d612
	inc hl			;d614
	djnz borra_linea		;d615
	ret			;d617
pinta_pieza_colores:
	ld hl,(0d4b8h)		;d618   ; el sitio del bufer de colores
	ld a,(0f97dh)		;d61b   ; filas, una de mas
	srl a		;d61e
	srl a		;d620
	srl a		;d622   ; lineas / 8
	inc a			;d624
	ld b,a			;d625
	ld a,(0d4bah)		;d626   ; colorLetras
	ld (pinta_pieza_color+1),a		;d629   ; escribe dentro de la instruccion de 0xD631
pinta_pieza_colores_fila:
	push bc			;d62c
	ld a,(0f97fh)		;d62d   ; el ancho
	ld b,a			;d630
pinta_pieza_color:
	ld (hl),000h		;d631   ; el color lo escribe 0xD626
	inc hl			;d633
	djnz pinta_pieza_color		;d634   ; una fila
	ld bc,00000h		;d636   ; a la fila siguiente; lo escribe 0xD5E6
	add hl,bc			;d639
	pop bc			;d63a
	djnz pinta_pieza_colores_fila		;d63b   ; todas
	ret			;d63d

; ----------------------------------------------------------------------
; VPOKE: direccion en 0xF977 y valor en 0xF975
; ----------------------------------------------------------------------
vpoke:
	ld hl,(0f977h)		;d63e   ; el puntero
	ld a,l			;d641
	di			;d642
	out (099h),a		;d643   ; al VDP: el byte bajo de la direccion, o el valor
	ld a,h			;d645
	or 040h		;d646   ; bit 6: escribir
	out (099h),a		;d648   ; y el byte alto, o el numero de registro
	ei			;d64a
vpoke_2:
	ld a,(0f975h)		;d64b   ; el valor
	out (098h),a		;d64e   ; a la VRAM
	ret			;d650
vpeek:
	ld hl,(0f977h)		;d651   ; el puntero
	ld a,l			;d654
	di			;d655
	out (099h),a		;d656   ; al VDP: el byte bajo de la direccion, o el valor
	ld a,h			;d658
	out (099h),a		;d659   ; y el byte alto, o el numero de registro
	ei			;d65b
	in a,(098h)		;d65c   ; lee
	ld (0f975h),a		;d65e   ; a el valor (o la columna)
	ret			;d661

; ----------------------------------------------------------------------
; ===== EL ARRANQUE DE LA BIBLIOTECA =====
; Busca RAM para la pagina 1 (0x4000-0x7FFF), donde el MSX tiene el BASIC, y pone su propia interrupcion en modo 2
; ----------------------------------------------------------------------
arranca:
	di			;d662   ; nada de interrupciones mientras tanto
	in a,(099h)		;d663   ; borra el aviso del VDP
	pop hl			;d665   ; la direccion de vuelta, antes de cambiar de pila
	ld (0d525h),sp		;d666   ; la pila del BASIC, para volver
	ld sp,0f55ch		;d66a   ; la pila nueva
	push hl			;d66d   ; la direccion de vuelta, en la pila nueva
	ld b,001h		;d66e   ; que ranura hay en la pagina 1
	call ranura_de_pagina		;d670   ; A = su numero de ranura
	ld (0d51fh),a		;d673   ; la del BASIC
	ld a,040h		;d676   ; busca RAM en la pagina 0x40
	ld (0d523h),a		;d678
	call busca_ram		;d67b
	jr c,sin_ram		;d67e   ; no hay
	ld a,(0d524h)		;d680   ; la ranura encontrada
	ld (0d520h),a		;d683
	ld hl,04111h		;d686   ; variables de 0x4111-0x4115 a cero
	ld bc,00005h		;d689
	call llena		;d68c
	call pone_registros		;d68f   ; los registros del VDP
	ld a,0c3h		;d692   ; un jp en 0xFEE4, el gancho de escribir en pantalla de la BIOS: el rst 0x18 acaba en 0xDC1B
	ld (0fee4h),a		;d694   ; 0xC3: jp
	ld hl,gancho_de_letra		;d697
	ld (0fee5h),hl		;d69a
	ld hl,04000h		;d69d   ; la tabla del modo 2: 257 bytes iguales a 0x41 en 0x4000-0x4100
	ld bc,00041h		;d6a0
arranca_tabla:
	ld (hl),c			;d6a3
	inc hl			;d6a4
	djnz arranca_tabla		;d6a5   ; 1 veces
	ld (hl),c			;d6a7
	ld a,0c3h		;d6a8   ; y en 0x4141, un jp a la interrupcion
	ld (04141h),a		;d6aa   ; a donde salta la interrupcion
	ld hl,interrupcion		;d6ad
	ld (04142h),hl		;d6b0
	ld a,040h		;d6b3   ; la tabla esta en la pagina 0x40
	ld i,a		;d6b5   ; I = 0x40
	im 2		;d6b7   ; modo 2
	ei			;d6b9
	jp cls		;d6ba   ; borra la pantalla y vuelve
sin_ram:
	ld a,00dh		;d6bd   ; un salto de linea
	call 000a2h		;d6bf   ; BIOS CHPUT - Displays one character
	ld hl,0d52eh		;d6c2   ; Insuficiente Ram+:
sin_ram_letra:
	ld a,(hl)			;d6c5
	cp 02bh		;d6c6   ; hasta el +
	jr z,sin_ram_fin		;d6c8
	call 000a2h		;d6ca   ; BIOS CHPUT - Displays one character
	inc hl			;d6cd
	jr sin_ram_letra		;d6ce
sin_ram_fin:
	ld a,0ffh		;d6d0   ; espera y reinicia el MSX
	call pausa		;d6d2
	rst 0			;d6d5   ; rst 0: arranque en frio
ranura_de_pagina:
	call 00138h		;d6d6   ; BIOS RSLREG - Reads the primary slot register | RSLREG: las cuatro ranuras primarias
	inc b			;d6d9
	push bc			;d6da
ranura_de_pagina_corre:
	dec b			;d6db   ; dos bits por pagina
	jr z,ranura_de_pagina_2		;d6dc
	rrca			;d6de
	rrca			;d6df   ; la pagina siguiente
	jr ranura_de_pagina_corre		;d6e0
ranura_de_pagina_2:
	and 003h		;d6e2
	ld e,a			;d6e4
	ld d,000h		;d6e5
	ld hl,0fcc1h		;d6e7   ; EXPTBL: esta ampliada?
	add hl,de			;d6ea
	ld e,a			;d6eb
	ld a,(hl)			;d6ec
	and 080h		;d6ed   ; bit 7: ampliada
	or e			;d6ef   ; ranura, con su bit 7
	ld e,a			;d6f0
	inc hl			;d6f1   ; y la ranura secundaria, en la copia de cuatro bytes mas alla
	inc hl			;d6f2
	inc hl			;d6f3
	inc hl			;d6f4
	ld a,(hl)			;d6f5
	pop bc			;d6f6
ranura_secundaria:
	dec b			;d6f7
	jr z,ranura_secundaria_2		;d6f8
	rrca			;d6fa
	rrca			;d6fb
	jr ranura_secundaria		;d6fc
ranura_secundaria_2:
	rlca			;d6fe
	rlca			;d6ff
	and 00ch		;d700   ; bits 2 y 3: la secundaria
	or e			;d702
	ret			;d703
busca_ram:
	xor a			;d704   ; desde la ranura 0
busca_ram_ranura:
	ld (0d521h),a		;d705
	ld e,a			;d708
	ld d,000h		;d709
	ld hl,0fcc1h		;d70b   ; EXPTBL, que ranuras estan ampliadas
	add hl,de			;d70e   ; su sitio en EXPTBL
	bit 7,(hl)		;d70f   ; si esta ampliada, mira sus cuatro
	jr nz,busca_ram_ampliada		;d711   ; si
	ld a,(0d523h)		;d713
	ld h,a			;d716
	ld a,(0d521h)		;d717
	ld (0d524h),a		;d71a
	call 00024h		;d71d   ; BIOS ENASLT - Switches to specified slot and page definitively | ENASLT: la pone en la pagina
	call es_ram		;d720   ; es RAM?
	jr nz,busca_ram_siguiente		;d723   ; no
	xor a			;d725   ; carry a cero: encontrada
	ret			;d726
busca_ram_siguiente:
	ld a,(0d521h)		;d727
	inc a			;d72a
	cp 004h		;d72b
	jr c,busca_ram_ranura		;d72d   ; las cuatro
	scf			;d72f   ; carry: no hay
	ret			;d730
busca_ram_ampliada:
	xor a			;d731
busca_ram_secundaria:
	ld (0d522h),a		;d732
	rlca			;d735
	rlca			;d736
	and 00ch		;d737   ; la secundaria, en los bits 2 y 3
	set 7,a		;d739   ; bit 7: ranura ampliada
	ld e,a			;d73b
	ld a,(0d521h)		;d73c
	or e			;d73f   ; mas la primaria
	ld e,a			;d740
	ld a,(0d523h)		;d741
	ld h,a			;d744
	ld a,e			;d745
	ld (0d524h),a		;d746
	call 00024h		;d749   ; BIOS ENASLT - Switches to specified slot and page definitively | ENASLT
	call es_ram		;d74c   ; es RAM?
	jr nz,busca_ram_sig_secundaria		;d74f
	xor a			;d751
	ret			;d752
busca_ram_sig_secundaria:
	ld a,(0d522h)		;d753
	inc a			;d756
	cp 004h		;d757
	jr c,busca_ram_secundaria		;d759   ; las cuatro
	jr busca_ram_siguiente		;d75b   ; a busca_ram_siguiente

; ----------------------------------------------------------------------
; Escribe DiNaMiC al principio de la pagina y mira si se queda escrito
; ----------------------------------------------------------------------
es_ram:
	ld a,(0d523h)		;d75d
	ld d,a			;d760   ; DE = 0x4000
	ld e,000h		;d761
	ld hl,0d527h		;d763   ; los siete bytes de 0xD527
	push de			;d766
	push hl			;d767
	ld bc,00007h		;d768
	ldir		;d76b   ; escribe la firma
	pop hl			;d76d
	pop de			;d76e
	ld b,007h		;d76f
es_ram_compara:
	ld a,(de)			;d771
	cp (hl)			;d772
	ret nz			;d773   ; no se ha quedado: no es RAM
	inc de			;d774
	inc hl			;d775
	djnz es_ram_compara		;d776   ; los siete
	ret			;d778

; ----------------------------------------------------------------------
; Quita la interrupcion propia y espera una de tres teclas para reiniciar el MSX. Solo se llega con una tecla de codigo 5, y en la tabla
; de 0xD4CE no hay ninguna
; ----------------------------------------------------------------------
sal_del_juego:
	di			;d779
	ld a,0c9h		;d77a   ; un ret en el gancho
	ld (0fee4h),a		;d77c   ; a el gancho de escribir letras de la BIOS
	im 1		;d77f   ; modo 1, el de la BIOS
sal_espera:
	call lee_filas		;d781
	ld a,025h		;d784   ; P
	call mira_tecla		;d786   ; la tecla 37
	jp z,reinicia_2		;d789   ; si esta pulsada
	ld a,01ch		;d78c   ; G
	call mira_tecla		;d78e   ; la tecla 28
	jr z,reinicia_1		;d791   ; si esta pulsada
	ld a,027h		;d793   ; R
	call mira_tecla		;d795   ; la tecla 39
	jr nz,sal_espera		;d798   ; si no esta pulsada
	call reinicia_3		;d79a
reinicia_1:
	jp 00000h		;d79d   ; BIOS CHKRAM - Tests RAM and sets RAM slot for the system  [alias: STARTUP, RESET, BOOT]
reinicia_2:
	jp 00000h		;d7a0   ; BIOS CHKRAM - Tests RAM and sets RAM slot for the system  [alias: STARTUP, RESET, BOOT]
reinicia_3:
	jp 00000h		;d7a3   ; BIOS CHKRAM - Tests RAM and sets RAM slot for the system  [alias: STARTUP, RESET, BOOT]
vuelve_al_basic:
	ld h,040h		;d7a6   ; pagina 0x40
	ld a,(0d51fh)		;d7a8   ; la ranura del BASIC
	call 00024h		;d7ab   ; BIOS ENASLT - Switches to specified slot and page definitively
	call 0006ch		;d7ae   ; BIOS INITXT - Switches to SCREEN 0 (text screen with 40*24 characters) | INITXT
	ei			;d7b1   ; y las interrupciones de la BIOS
	ld sp,(0d525h)		;d7b2   ; la pila de antes
	ret			;d7b6
v_409b:
	jp 0409bh		;d7b7   ; jp 0x409B, un sitio que no es de nada. Nadie entra por aqui

; ----------------------------------------------------------------------
; ===== LA INTERRUPCION ===== Una vez por cuadro: musica o efecto, reloj y teclado
; ----------------------------------------------------------------------
interrupcion:
	di			;d7ba   ; no a medias
	push af			;d7bb
	in a,(099h)		;d7bc   ; el VDP avisa con el bit 7
	and a			;d7be
	jp p,interrupcion_fin		;d7bf   ; no era el
	push bc			;d7c2
	push hl			;d7c3
	push de			;d7c4
	push ix		;d7c5
	push iy		;d7c7   ; todos los registros que se usan
	call nada_de_musica		;d7c9   ; la musica o el efecto: la direccion la escribe el programa
	call reloj		;d7cc   ; el reloj
	call mira_teclado		;d7cf   ; el teclado
	pop iy		;d7d2
	pop ix		;d7d4
	pop de			;d7d6
	pop hl			;d7d7
	pop bc			;d7d8
interrupcion_fin:
	pop af			;d7d9
	ei			;d7da   ; otra vez
nada_de_musica:
	ret			;d7db
reloj:
	ld hl,(04111h)		;d7dc   ; cuadros desde el arranque
	inc hl			;d7df
	ld (04111h),hl		;d7e0   ; a cuadros
	ld a,h			;d7e3
	or l			;d7e4
	jr nz,reloj_azar		;d7e5   ; no ha dado la vuelta
	ld hl,04113h		;d7e7   ; el tercer byte
	inc (hl)			;d7ea
reloj_azar:
	ld hl,(04114h)		;d7eb   ; y la semilla del azar cambia tambien en cada cuadro
	inc hl			;d7ee
	ld (04114h),hl		;d7ef   ; a la semilla
	ret			;d7f2
mira_teclado:
	call lee_filas		;d7f3
	jp que_tecla		;d7f6
cls:
	call apaga_pantalla		;d7f9   ; la pantalla, apagada
	ld hl,00000h		;d7fc   ; el cursor, arriba a la izquierda
	ld (04102h),hl		;d7ff   ; a fila del cursor
	ld bc,01800h		;d802   ; patrones a cero
	xor a			;d805
	call llena_vram		;d806
	ld hl,02000h		;d809   ; colores al de 0xD1BC
	ld bc,01800h		;d80c
	ld a,0e1h		;d80f
	call llena_vram		;d811   ; 0x1800 bytes
	ld hl,01800h		;d814   ; nombres 0-255 tres veces
	ld bc,00300h		;d817
	xor a			;d81a
	call cuenta_en_vram		;d81b   ; 768 nombres
pantallaPuesta:
	nop			;d81e   ; un hueco usado de variable: con 1, la pantalla ya se ha encendido. Aqui nadie la mira
apunta_y_enciende:
	ld a,001h		;d81f
	ld (pantallaPuesta),a		;d821   ; escribe dentro de la instruccion de 0xD81E
enciende_pantalla:
	ld hl,0d4c3h		;d824
	set 6,(hl)		;d827   ; bit 6: pantalla encendida
registro_1:
	ld b,(hl)			;d829
	ld c,001h		;d82a
escribe_registro:
	ld a,b			;d82c   ; el valor en B y el registro en C
	out (099h),a		;d82d   ; al VDP: el byte bajo de la direccion, o el valor
	ld a,c			;d82f
	or 080h		;d830   ; bit 7: es un registro
	out (099h),a		;d832   ; y el byte alto, o el numero de registro
	ret			;d834
apaga_pantalla:
	ld hl,0d4c3h		;d835
	res 6,(hl)		;d838   ; bit 6 a cero: apagada
	jr registro_1		;d83a
pone_registros:
	ld hl,0d4c9h		;d83c   ; del 7 al 0
	ld c,007h		;d83f
pone_registro:
	ld b,(hl)			;d841
	call escribe_registro		;d842
	dec hl			;d845
	dec c			;d846
	jp p,pone_registro		;d847   ; los ocho
	ret			;d84a
llena_vram:
	ld e,a			;d84b
	ld a,l			;d84c   ; direccion de escritura
	out (099h),a		;d84d   ; al VDP: el byte bajo de la direccion, o el valor
	ld a,h			;d84f
	or 040h		;d850
	out (099h),a		;d852   ; direccion
llena_vram_byte:
	ld a,e			;d854
	out (098h),a		;d855   ; un byte
	dec bc			;d857
	ld a,b			;d858
	or c			;d859
	jr nz,llena_vram_byte		;d85a   ; todos
	ret			;d85c
cuenta_en_vram:
	ld e,a			;d85d
	ld a,l			;d85e   ; direccion de escritura
	out (099h),a		;d85f   ; al VDP: el byte bajo de la direccion, o el valor
	ld a,h			;d861
	or 040h		;d862
	out (099h),a		;d864   ; y el byte alto, o el numero de registro
cuenta_en_vram_byte:
	ld a,e			;d866
	out (098h),a		;d867   ; el nombre
	inc e			;d869   ; 0, 1, 2... 255 y vuelta a empezar
	dec bc			;d86a
	ld a,b			;d86b
	or c			;d86c
	jr nz,cuenta_en_vram_byte		;d86d   ; todos
	ret			;d86f

; ----------------------------------------------------------------------
; Llena con ceros
; ----------------------------------------------------------------------
llena:
	ld (hl),000h		;d870   ; el byte
	push hl			;d872   ; y se copia hacia delante
	pop de			;d873
	inc de			;d874
	dec bc			;d875
	ldir		;d876   ; el byte se va copiando a si mismo
	ret			;d878
borde:
	ld (0d4c9h),a		;d879
	ld b,a			;d87c
	ld c,007h		;d87d   ; registro 7 del VDP
	jr escribe_registro		;d87f   ; a escribe_registro
papel:
	ld b,a			;d881   ; cambia los cuatro bits de abajo del color
	ld a,(0d4bah)		;d882   ; colorLetras
	and 0f0h		;d885   ; se queda con la tinta
	jr junta_color		;d887
tinta:
	rlca			;d889   ; y los de arriba
	rlca			;d88a
	rlca			;d88b
	rlca			;d88c   ; a los cuatro bits de arriba
	ld b,a			;d88d
	ld a,(0d4bah)		;d88e   ; colorLetras
	and 00fh		;d891
junta_color:
	or b			;d893   ; y los dos juntos
	ld (0d4bah),a		;d894   ; a colorLetras
	ret			;d897
lee_teclado:
	di			;d898
	call lee_filas		;d899
	ei			;d89c
	ret			;d89d
lee_filas:
	ld hl,04104h		;d89e   ; a 0x4104: nueve filas de teclas y dos de palanca
	xor a			;d8a1
lee_fila:
	push af			;d8a2
	call 00141h		;d8a3   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | SNSMAT
	di			;d8a6
	ld (hl),a			;d8a7   ; su fila
	inc hl			;d8a8
	pop af			;d8a9
	inc a			;d8aa
	cp 009h		;d8ab
	jr c,lee_fila		;d8ad   ; nueve filas
	ld a,001h		;d8af   ; los dos mandos: su palanca y su boton
	ld (04121h),a		;d8b1   ; a que mando
	call lee_mando		;d8b4
	ld a,003h		;d8b7   ; mando 2
	ld (04121h),a		;d8b9   ; a que mando
	dec a			;d8bc   ; y su puerto
lee_mando:
	push hl			;d8bd
	call 000d5h		;d8be   ; BIOS GTSTCK - Returns the joystick status | GTSTCK
	di			;d8c1
	ld hl,0d516h		;d8c2   ; el bit que toca
	ld e,a			;d8c5
	ld d,000h		;d8c6
	add hl,de			;d8c8
	ld a,(hl)			;d8c9   ; el dibujo de bits de esa direccion
	pop hl			;d8ca
	ld (hl),a			;d8cb
	push hl			;d8cc
	ld a,(04121h)		;d8cd   ; que mando
	call 000d8h		;d8d0   ; BIOS GTTRIG - Returns current trigger status | GTTRIG
	di			;d8d3
	pop hl			;d8d4
	cp 0ffh		;d8d5   ; no pulsado
	jr nz,lee_mando_fin		;d8d7
	res 0,(hl)		;d8d9   ; con el boton, el bit 0
lee_mando_fin:
	inc hl			;d8db
	ret			;d8dc

; ----------------------------------------------------------------------
; Busca la primera tecla pulsada; deja su numero en 0x410F y su letra en 0x4110
; ----------------------------------------------------------------------
que_tecla:
	ld hl,04104h		;d8dd   ; las filas del teclado
	ld b,00ah		;d8e0
que_tecla_fila:
	ld a,(hl)			;d8e2
	cp 0ffh		;d8e3
	jr z,que_tecla_siguiente		;d8e5   ; nada en esta fila
	ld c,000h		;d8e7
que_tecla_bit:
	rrca			;d8e9
	jr nc,que_tecla_numero		;d8ea   ; aqui esta
	inc c			;d8ec
	jr que_tecla_bit		;d8ed
que_tecla_numero:
	ld a,00ah		;d8ef
	sub b			;d8f1   ; fila = 10 - las que quedan
	rlca			;d8f2   ; fila x 8 + bit
	rlca			;d8f3
	rlca			;d8f4
	add a,c			;d8f5
	ld (0410fh),a		;d8f6   ; a numero de la tecla
	ld e,a			;d8f9
	ld d,000h		;d8fa
	ld hl,(0d4cch)		;d8fc   ; su letra
	add hl,de			;d8ff
	ld a,(hl)			;d900
	cp 005h		;d901
	jp z,sal_del_juego		;d903   ; adios
que_tecla_guarda:
	ld (04110h),a		;d906   ; a su letra
	ret			;d909
que_tecla_siguiente:
	inc hl			;d90a
	djnz que_tecla_fila		;d90b   ; las diez filas
	ld (0410fh),a		;d90d   ; 0xFF: ninguna
	jr que_tecla_guarda		;d910
mira_tecla:
	ld l,a			;d912
	srl l		;d913   ; numero / 8, la fila
	srl l		;d915
	srl l		;d917   ; / 8
	ld bc,04104h		;d919   ; las filas del teclado
	ld h,000h		;d91c
	add hl,bc			;d91e
	and 007h		;d91f   ; numero mod 8, el bit
	rlca			;d921
	rlca			;d922
	rlca			;d923
	or 046h		;d924   ; 0x46 + 8 x bit: el segundo byte de bit n,(hl)
	ld (0d92ah),a		;d926   ; el bit, escrito dentro del propio bit n,(hl)
	bit 0,(hl)		;d929   ; bit n: 0 si esta pulsada
	ret			;d92b
inkey:
	call mira_tecla		;d92c
	ld h,000h		;d92f
	jr z,inkey_si		;d931   ; pulsada
	ld a,0ffh		;d933   ; 0xFF si no esta pulsada
	ld l,a			;d935
	ret			;d936
inkey_si:
	xor a			;d937   ; 0 si lo esta
	ld l,a			;d938
	ret			;d939

; ----------------------------------------------------------------------
; RND: la semilla por 41 (sumas y desplazamientos), sin el bit 15
; ----------------------------------------------------------------------
azar:
	push de			;d93a
	ld hl,(04114h)		;d93b   ; la semilla
	ld d,h			;d93e
	ld e,l			;d93f
	add hl,hl			;d940
	add hl,hl			;d941   ; x 4
	add hl,de			;d942   ; x 5
	add hl,hl			;d943
	add hl,hl			;d944
	add hl,hl			;d945   ; x 40
	add hl,de			;d946   ; x 41
	res 7,h		;d947   ; sin signo
	ld (04114h),hl		;d949   ; a la semilla
	ld a,l			;d94c   ; el byte bajo, para quien quiera un byte
	pop de			;d94d
	ret			;d94e
azar_entre:
	ld de,(0f975h)		;d94f   ; los dos limites
	ld hl,(0f977h)		;d953   ; el puntero
	push de			;d956
	xor a			;d957
	sbc hl,de		;d958   ; lo que va de uno a otro
	push hl			;d95a
	pop bc			;d95b
	ld hl,07fffh		;d95c
	call divide		;d95f   ; paso
	push hl			;d962
	call azar		;d963   ; el azar, a escala
	pop bc			;d966
	call divide		;d967   ; azar / paso
	pop de			;d96a
	add hl,de			;d96b   ; mas el primero
	ld (0f975h),hl		;d96c   ; a el valor (o la columna)
	ret			;d96f
doke:
	ex de,hl			;d970
	ld (hl),e			;d971   ; la palabra
	inc hl			;d972
	ld (hl),d			;d973
	inc hl			;d974
	ex de,hl			;d975
	ret			;d976

; ----------------------------------------------------------------------
; ===== INPUT ===== Que letras se admiten: aqui 0-9 y A-F
; ----------------------------------------------------------------------
letra_hexa:
	cp 030h		;d977
	jr c,input_tecla		;d979   ; menor que el 0
	cp 03ah		;d97b
	jr c,cifra		;d97d   ; 0 a 9
	cp 041h		;d97f
	jr c,input_tecla		;d981   ; entre el 9 y la A
	cp 047h		;d983
	jr nc,input_tecla		;d985   ; mayor que la F
	rst 18h			;d987   ; la pinta
	sub 037h		;d988   ; A = 10
	jr input_guarda		;d98a   ; a input_guarda
letra_decimal:
	cp 026h		;d98c   ; un & cambia a hexadecimal
	jr nz,letra_decimal_2		;d98e   ; no lo es
	rst 18h			;d990
	jr input_hexa		;d991
letra_decimal_2:
	cp 030h		;d993
	jr c,input_tecla		;d995   ; no es cifra: otra tecla
	cp 03ah		;d997
	jr nc,input_tecla		;d999   ; tampoco
cifra:
	rst 18h			;d99b   ; la pinta y la pasa a numero
	sub 030h		;d99c   ; 0 a 9
	jr input_guarda		;d99e   ; a input_guarda
input_numero:
	ld bc,0000ah		;d9a0   ; base 10, cinco cifras
	ld a,005h		;d9a3
	ld de,letra_decimal		;d9a5
	jr L_D9BD		;d9a8
input_hexa:
	ld bc,00010h		;d9aa   ; base 16, cuatro cifras
	ld a,004h		;d9ad
	ld de,letra_hexa		;d9af
	jr L_D9BD		;d9b2
input_texto:
	ld bc,00000h		;d9b4   ; base 0: letras sin convertir
	ld a,(0f975h)		;d9b7   ; el valor (o la columna)
	ld de,input_pinta		;d9ba
L_D9BD:
	nop			;d9bd
	nop			;d9be
	nop			;d9bf
	nop			;d9c0
	ld (0411eh),a		;d9c1   ; a cifras que caben, o 0xC9 al imprimir
	ld (0411fh),bc		;d9c4   ; a la base
	ld de,04146h		;d9c8   ; las cifras tecleadas
	ld b,000h		;d9cb
input_cursor:
	ld a,02dh		;d9cd   ; el cursor, un guion: lo pinta y vuelve atras
	rst 18h			;d9cf
	ld a,008h		;d9d0
	rst 18h			;d9d2   ; y atras: el cursor se queda encima
	ld a,0ffh		;d9d3
	ld (de),a			;d9d5   ; fin de lo tecleado
input_tecla:
	call espera_tecla_lib		;d9d6
	cp 00dh		;d9d9
	jr z,L_DA01		;d9db
	cp 010h		;d9dd
	jr z,input_borra		;d9df   ; a input_borra
	cp 020h		;d9e1
	jr c,input_tecla		;d9e3
	cp 05bh		;d9e5
	jr nc,input_tecla		;d9e7
	nop			;d9e9
	nop			;d9ea
	nop			;d9eb
	nop			;d9ec
	nop			;d9ed
	nop			;d9ee
	nop			;d9ef
input_pinta:
	rst 18h			;d9f0   ; la pinta
input_guarda:
	ld (de),a			;d9f1   ; y la guarda
	inc de			;d9f2
	ld a,0ffh		;d9f3
	ld (de),a			;d9f5
	inc b			;d9f6   ; una mas
	ld a,b			;d9f7
	ld hl,0411eh		;d9f8   ; cifras que caben, o 0xC9 al imprimir
	cp (hl)			;d9fb   ; con todas las cifras acaba solo, sin RETURN
	jr c,input_cursor		;d9fc   ; caben mas
input_fin:
	ld (04123h),a		;d9fe   ; con que tecla ha acabado
L_DA01:
	ld a,020h		;da01   ; borra el cursor
	rst 18h			;da03
	ld a,(0411fh)		;da04   ; base 0: solo interesa el largo
	or a			;da07
	jr nz,input_convierte		;da08   ; si la base no es 0
	ld a,b			;da0a   ; cuantas
	ld (0f975h),a		;da0b   ; a el valor (o la columna)
	ret			;da0e
input_convierte:
	ld de,04146h		;da0f   ; las cifras tecleadas
	ld hl,00000h		;da12
	xor a			;da15
	ld (04122h),a		;da16   ; a hay signo menos
input_convierte_una:
	ld a,(de)			;da19   ; cada cifra
	cp 02dh		;da1a   ; hay un menos: el resultado cambiara de signo
	jr nz,input_convierte_cifra		;da1c
	ld a,001h		;da1e
	ld (04122h),a		;da20   ; a hay signo menos
	jr input_convierte_sig		;da23
input_convierte_cifra:
	cp 0ffh		;da25   ; fin de lo tecleado
	jr z,input_signo		;da27
	push af			;da29
	ld bc,(0411fh)		;da2a   ; lo que hay por la base, mas la cifra, sin mirar si se pasa de 16 bits
	call multiplica		;da2e   ; por la base
	pop af			;da31
	sub 030h		;da32   ; de letra a numero
	cp 009h		;da34   ; del 0 al 8. Con un 9 o cualquier otra cosa acaba aqui, y lo que habia ya esta multiplicado por diez
	jr nc,input_signo		;da36
	ld c,a			;da38
	ld b,000h		;da39
	add hl,bc			;da3b
input_convierte_sig:
	inc de			;da3c
	jr input_convierte_una		;da3d
input_signo:
	ld a,(04122h)		;da3f   ; hay signo menos
	or a			;da42
	ret z			;da43   ; no lo habia
cambia_signo:
	ld a,h			;da44   ; complemento a dos
	cpl			;da45
	ld h,a			;da46
	ld a,l			;da47
	cpl			;da48
	ld l,a			;da49
	inc hl			;da4a   ; y uno mas
	ret			;da4b
input_borra:
	ld a,b			;da4c
	or a			;da4d
	jp z,input_cursor		;da4e
	dec de			;da51
	dec b			;da52   ; una cifra menos
	ld a,020h		;da53
	rst 18h			;da55   ; borra el cursor
	ld a,008h		;da56
	rst 18h			;da58   ; y dos atras
	ld a,010h		;da59
input_borra_2:
	rst 18h			;da5b
	jp input_cursor		;da5c
multiplica:
	push de			;da5f
	ld de,00000h		;da60
	ex de,hl			;da63
	ld a,010h		;da64   ; dieciseis bits
multiplica_bit:
	srl b		;da66
	rr c		;da68   ; el bit que toca del segundo
	jr nc,multiplica_dobla		;da6a
	add hl,de			;da6c   ; suma
multiplica_dobla:
	sla e		;da6d   ; el primero, por dos
	rl d		;da6f
	dec a			;da71
	jr nz,multiplica_bit		;da72   ; los dieciseis
	pop de			;da74
	ret			;da75
divide:
	push de			;da76
	ld de,00000h		;da77
	ex de,hl			;da7a
	ld a,010h		;da7b
divide_bit:
	rl e		;da7d   ; baja el bit siguiente
	rl d		;da7f
	adc hl,hl		;da81
	sbc hl,bc		;da83   ; cabe?
	jr nc,divide_guarda		;da85
	add hl,bc			;da87   ; no: se repone
divide_guarda:
	ccf			;da88
	dec a			;da89
	jr nz,divide_bit		;da8a   ; los dieciseis
	rl e		;da8c
	rl d		;da8e
	ld (0411ah),hl		;da90   ; el resto, a 0x411A
	ex de,hl			;da93   ; HL, el cociente
	pop de			;da94
	ret			;da95
multiplica_byte:
	ld l,a			;da96
	ld b,008h		;da97
	xor a			;da99
multiplica_byte_bit:
	srl c		;da9a
	jr nc,multiplica_byte_dobla		;da9c
	add a,l			;da9e   ; suma
multiplica_byte_dobla:
	sla l		;da9f
	djnz multiplica_byte_bit		;daa1   ; ocho bits
	ret			;daa3
divide_byte:
	ld l,a			;daa4
	xor a			;daa5
	ld b,008h		;daa6
divide_byte_bit:
	rl l		;daa8
	adc a,a			;daaa
	sbc a,c			;daab   ; cabe?
	jr nc,divide_byte_guarda		;daac
	add a,c			;daae   ; no: se repone
divide_byte_guarda:
	ccf			;daaf
	djnz divide_byte_bit		;dab0   ; ocho bits
	rl l		;dab2
	ld (0411ah),a		;dab4   ; a el resto
	ld a,l			;dab7
	ret			;dab8

; ----------------------------------------------------------------------
; Con la columna en E y la linea en A: HL = bufer de patrones + linea x ancho + columna; 0xD1BA = lo mismo en el de colores, con linea / 8
; ----------------------------------------------------------------------
direccion:
	ld d,000h		;dab9
	push de			;dabb
	ld e,a			;dabc
	push de			;dabd
	ld hl,00000h		;dabe
	ld ix,00000h		;dac1
	ld a,(0d4b3h)		;dac5   ; ancho del bufer
	ld b,006h		;dac8
direccion_bit:
	rrca			;daca
	jr nc,direccion_dobla		;dacb   ; ese bit del ancho no esta
	add hl,de			;dacd   ; suma
direccion_dobla:
	sla e		;dace
	rl d		;dad0   ; columna, por dos
	djnz direccion_bit		;dad2   ; seis bits: el ancho es menor de 64
	pop de			;dad4
	srl e		;dad5   ; linea / 8
	srl e		;dad7
	srl e		;dad9
	ld a,(0d4b3h)		;dadb   ; anchoBufer
	ld b,006h		;dade
direccion_color_bit:
	rrca			;dae0
	jr nc,direccion_color_dobla		;dae1
	add ix,de		;dae3   ; suma
direccion_color_dobla:
	sla e		;dae5
	rl d		;dae7
	djnz direccion_color_dobla		;dae9   ; 6 veces
	pop bc			;daeb
	ld de,(0d4b6h)		;daec   ; mas el principio del bufer de colores
	add ix,de		;daf0
	add ix,bc		;daf2   ; y la columna
	ld (0d4b8h),ix		;daf4   ; a pColorAqui
	ld de,(0d4b4h)		;daf8   ; y el de patrones
	add hl,de			;dafc
	add hl,bc			;dafd   ; y la columna
	ret			;dafe
pausa:
	or a			;daff   ; PAUSE 0 espera una tecla
	jr nz,pausa_veces		;db00
espera_tecla_lib:
	push hl			;db02
	push bc			;db03
	push de			;db04
espera_soltar:
	call espera_y_lee		;db05
	ld a,(04110h)		;db08   ; su letra
	cp 0ffh		;db0b
	jr nz,espera_soltar		;db0d   ; primero, que se suelte la que hubiera
espera_pulsar:
	call espera_y_lee		;db0f
	ld a,(04110h)		;db12   ; su letra
	cp 0ffh		;db15
	jr z,espera_pulsar		;db17   ; y luego, que se pulse otra
	pop de			;db19
	pop bc			;db1a
	pop hl			;db1b
	ret			;db1c
pausa_veces:
	ld b,a			;db1d
pausa_vuelta:
	ld hl,00362h		;db1e   ; 866 vueltas
pausa_bucle:
	dec hl			;db21
	ld a,h			;db22
	or l			;db23
	jr nz,pausa_bucle		;db24   ; unos 27 milisegundos
	djnz pausa_vuelta		;db26   ; tantas veces como diga A
	ret			;db28
espera_y_lee:
	ld a,005h		;db29   ; una pausa corta, contra los rebotes
	call pausa_veces		;db2b
	call lee_teclado		;db2e
	jp que_tecla		;db31
imprime_byte:
	ld l,a			;db34
	ld h,000h		;db35

; ----------------------------------------------------------------------
; Los numeros son enteros con signo: del 32768 en adelante salen como negativos
; ----------------------------------------------------------------------
imprime_numero:
	xor a			;db37
	ld (04122h),a		;db38   ; a hay signo menos
	bit 7,h		;db3b   ; negativo?
	jr z,imprime_modo		;db3d   ; no: directo a las cifras
	ld a,02dh		;db3f   ; un menos
	ld (04122h),a		;db41   ; a hay signo menos
	call cambia_signo		;db44   ; y el numero, en positivo
imprime_modo:
	ld a,(0d4afh)		;db47   ; como se tratan los ceros de delante
	cp 001h		;db4a
	jr c,imprime_modo_0		;db4c   ; modo 0
	jr z,imprime_modo_1		;db4e   ; modo 1
	ld bc,cero_es_espacio		;db50
	xor a			;db53
	jr imprime_base		;db54
imprime_modo_0:
	call imprime_menos		;db56
	ld bc,cero_se_salta		;db59
	ld a,0c9h		;db5c   ; un ret: el signo ya ha salido
	jr imprime_base		;db5e
imprime_modo_1:
	ld bc,cero_se_imprime		;db60
	xor a			;db63
imprime_base:
	ld (0411ch),bc		;db64   ; a la rutina que decide
	ld (0411eh),a		;db68   ; a cifras que caben, o 0xC9 al imprimir
	ld a,(0d4b0h)		;db6b   ; en hexadecimal?
	or a			;db6e
	jr z,imprime_decimal		;db6f   ; no
	ld a,h			;db71
	call nibble_alto		;db72   ; cuatro cifras hexadecimales
	call imprime_cifra		;db75
	ld a,h			;db78
	call nibble_bajo		;db79
	call imprime_cifra		;db7c
	ld a,l			;db7f
	call nibble_alto		;db80
	call imprime_cifra		;db83
	ld a,l			;db86
	call nibble_bajo		;db87
	jr imprime_unidades		;db8a
imprime_decimal:
	ld de,que_tecla_numero+1		;db8c   ; restando 10000, 1000, 100 y 10
	call cifra_decimal		;db8f
	ld de,0fc18h		;db92
	call cifra_decimal		;db95
	ld de,0ff9ch		;db98
	call cifra_decimal		;db9b
	ld de,0fff6h		;db9e
	call cifra_decimal		;dba1
	ld a,l			;dba4   ; las unidades
	add a,030h		;dba5
imprime_unidades:
	rst 18h			;dba7   ; la ultima cifra sale siempre
	ld a,(0411eh)		;dba8   ; cifras que caben, o 0xC9 al imprimir
	or a			;dbab
	ret nz			;dbac   ; el signo ya ha salido
imprime_menos:
	ld a,(04122h)		;dbad   ; hay signo menos
	or a			;dbb0
	ret z			;dbb1   ; no hay signo
	rst 18h			;dbb2
	ret			;dbb3
cifra_decimal:
	ld c,02fh		;dbb4   ; una antes del 0
cifra_decimal_resta:
	inc c			;dbb6
	add hl,de			;dbb7   ; resta
	jr c,cifra_decimal_resta		;dbb8   ; cabe otra vez
	ex de,hl			;dbba
	ld a,d			;dbbb
	call cambia_signo		;dbbc
	cpl			;dbbf
	add hl,de			;dbc0   ; repone lo restado de mas
	ld d,a			;dbc1
	ld a,c			;dbc2   ; la cifra
imprime_cifra:
	push hl			;dbc3
	ld hl,(0411ch)		;dbc4   ; la rutina que decide
	jp (hl)			;dbc7   ; a 0xDBC8, 0xDBD5 o 0xDBD8, segun lo que haya que hacer con los ceros
cero_se_salta:
	pop hl			;dbc8
	cp 030h		;dbc9
	ret z			;dbcb   ; un cero de delante: nada
primera_cifra:
	ld bc,cero_se_imprime		;dbcc   ; desde ahora se imprimen todas
	ld (0411ch),bc		;dbcf   ; a la rutina que decide
	rst 18h			;dbd3
	ret			;dbd4
cero_se_imprime:
	pop hl			;dbd5
	rst 18h			;dbd6
	ret			;dbd7
cero_es_espacio:
	pop hl			;dbd8
	cp 030h		;dbd9
	jr nz,primera_cifra		;dbdb   ; cifra distinta de cero
	ld a,020h		;dbdd
	rst 18h			;dbdf
	ret			;dbe0
nibble_alto:
	and 0f0h		;dbe1
	rra			;dbe3
	rra			;dbe4
	rra			;dbe5
	rra			;dbe6
nibble_a_letra:
	add a,030h		;dbe7
	cp 03ah		;dbe9
	ret c			;dbeb   ; 0 a 9
	add a,007h		;dbec   ; A a F
	ret			;dbee
nibble_bajo:
	and 00fh		;dbef
	jr nibble_a_letra		;dbf1
imprime_texto:
	pop hl			;dbf3   ; el texto va detras del call
	ld a,(hl)			;dbf4
	inc hl			;dbf5
	push hl			;dbf6   ; la direccion de vuelta, detras del texto
	or a			;dbf7   ; el 0 lo acaba y se sigue por ahi
	ret z			;dbf8   ; se acabo el texto
	rst 18h			;dbf9   ; letra a letra
	jr imprime_texto		;dbfa
color_de_letra_vram:
	ld a,l			;dbfc
	di			;dbfd
	out (099h),a		;dbfe   ; al VDP: el byte bajo de la direccion, o el valor
	ld a,h			;dc00
	add a,020h		;dc01   ; 0x2000 mas arriba, los colores
	out (099h),a		;dc03   ; direccion
	ei			;dc05
	ld de,0d4bah		;dc06   ; colorLetras
	ld b,008h		;dc09
color_de_letra_linea:
	ld a,(de)			;dc0b
	out (098h),a		;dc0c   ; ocho veces
	nop			;dc0e
	inc de			;dc0f
	djnz color_de_letra_linea		;dc10   ; 8 veces
	ret			;dc12
color_de_letra_bufer:
	ld hl,(0d4b8h)		;dc13   ; pColorAqui
	ld a,(0d4bah)		;dc16   ; colorLetras
	ld (hl),a			;dc19
	ret			;dc1a

; ----------------------------------------------------------------------
; ===== PINTAR UNA LETRA ===== Aqui llega el rst 0x18 por el gancho de la BIOS (0xFEE4)
; ----------------------------------------------------------------------
gancho_de_letra:
	push bc			;dc1b
	push de			;dc1c
	push hl			;dc1d
	call pinta_letra		;dc1e   ; la pinta
	pop hl			;dc21
	pop de			;dc22
	pop bc			;dc23
	pop af			;dc24   ; tira las dos direcciones de la BIOS y no vuelve a ella
	pop af			;dc25
	ret			;dc26
pinta_letra:
	cp 020h		;dc27   ; los codigos de control
	jr nc,pinta_letra_normal		;dc29   ; no es de control
	cp 00dh		;dc2b
	jp z,linea_nueva		;dc2d   ; 13: linea nueva
	cp 008h		;dc30
	jp z,atras		;dc32   ; 8: atras
	cp 009h		;dc35
	jp z,tabulador		;dc37   ; 9: tabulador
	cp 010h		;dc3a
	jp z,borra_letra		;dc3c   ; 16: borra
pinta_letra_normal:
	ld l,a			;dc3f
	ld h,000h		;dc40
	add hl,hl			;dc42   ; ocho bytes por letra
	add hl,hl			;dc43
	add hl,hl			;dc44
	ld de,(0d4cah)		;dc45   ; pLetras
	add hl,de			;dc49   ; HL, su dibujo
	ld a,(0d4b2h)		;dc4a   ; a la pantalla o al bufer?
	or a			;dc4d
	jr nz,pinta_letra_bufer		;dc4e   ; al bufer
	ex de,hl			;dc50
	ld a,(04103h)		;dc51   ; columna x 8
	rlca			;dc54
	rlca			;dc55
	rlca			;dc56
	ld l,a			;dc57
	di			;dc58
	out (099h),a		;dc59   ; al VDP: el byte bajo de la direccion, o el valor
	ld a,(04102h)		;dc5b   ; la fila es el byte alto
	or 040h		;dc5e   ; bit 6: escribir
	ld h,a			;dc60
	out (099h),a		;dc61   ; y el byte alto, o el numero de registro
	ei			;dc63
	ld b,008h		;dc64
pinta_letra_vram:
	ld a,(de)			;dc66
	out (098h),a		;dc67   ; ocho lineas
	inc de			;dc69
	djnz pinta_letra_vram		;dc6a   ; 8 veces
	call color_de_letra_vram		;dc6c   ; y su color
	jr avanza_cursor		;dc6f
pinta_letra_bufer:
	push hl			;dc71
	ld a,(04103h)		;dc72   ; columna del cursor
	ld e,a			;dc75
	ld a,(04102h)		;dc76   ; fila del cursor
	rlca			;dc79
	rlca			;dc7a
	rlca			;dc7b
	call direccion		;dc7c   ; HL, su sitio en el bufer
	ld a,(0d4b3h)		;dc7f   ; anchoBufer
	ld e,a			;dc82
	ld d,000h		;dc83
	pop ix		;dc85
	ld b,008h		;dc87
pinta_letra_linea:
	ld a,(ix+000h)		;dc89   ; una linea
	nop			;dc8c
	ld (hl),a			;dc8d
	inc ix		;dc8e
	add hl,de			;dc90   ; a la linea de abajo
	djnz pinta_letra_linea		;dc91   ; 8 veces
	call color_de_letra_bufer		;dc93   ; y su color
avanza_cursor:
	ld a,(04103h)		;dc96   ; columna del cursor
	inc a			;dc99
	ld hl,0d4b3h		;dc9a   ; pasa de la ultima columna?
	cp (hl)			;dc9d
	jr c,pone_columna		;dc9e   ; no
linea_nueva:
	xor a			;dca0
	ld (04103h),a		;dca1   ; a columna del cursor
	ld a,(04102h)		;dca4   ; fila del cursor
	inc a			;dca7
	cp 018h		;dca8
	jr c,pone_fila		;dcaa   ; no ha llegado abajo
	xor a			;dcac   ; vuelve arriba del todo
pone_fila:
	ld (04102h),a		;dcad   ; a fila del cursor
	ret			;dcb0
pone_columna:
	ld (04103h),a		;dcb1   ; a columna del cursor
	ret			;dcb4
atras:
	ld a,(04103h)		;dcb5   ; columna del cursor
	or a			;dcb8
	jr nz,atras_una		;dcb9   ; dentro de la linea
	ld a,(0d4b3h)		;dcbb   ; anchoBufer
	dec a			;dcbe
	ld (04103h),a		;dcbf   ; a columna del cursor
	ld a,(04102h)		;dcc2   ; fila del cursor
	or a			;dcc5
	jr nz,sube_una		;dcc6   ; hay linea encima
	ld a,017h		;dcc8   ; la ultima
	jr pone_fila		;dcca
atras_una:
	dec a			;dccc
	jr pone_columna		;dccd
sube_una:
	dec a			;dccf
	jr pone_fila		;dcd0
tabulador:
	ld a,(04103h)		;dcd2   ; columna del cursor
	or a			;dcd5
	ret z			;dcd6   ; si columna del cursor es 0
	ld b,a			;dcd7
	ld a,(0d4b1h)		;dcd8   ; anchoTab
	ld c,a			;dcdb
tabulador_salta:
	cp b			;dcdc
	jr nc,pone_columna		;dcdd   ; el siguiente multiplo
	add a,c			;dcdf
	ld hl,0d4b3h		;dce0   ; anchoBufer
	cp (hl)			;dce3
	jr c,tabulador_salta		;dce4
	jr linea_nueva		;dce6   ; a linea_nueva
borra_letra:
	call atras		;dce8   ; atras
	ld a,020h		;dceb
	call 01027h		;dced   ; un espacio encima
