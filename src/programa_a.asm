; ==========================================================================
; AFTER THE WAR - MSX (Dinamic) - el programa de la primera parte (cara A)
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0b5a4


; ======================================================================
; CODIGO 0xb5a4..0xb69a  (246 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== AFTER THE WAR, PRIMERA PARTE: EL PROGRAMA =====
; A pie por la calle, tres fases de 320 columnas (una columna son cuatro puntos). Todo se dibuja en un bufer de 40 caracteres x 104
; lineas (0x4AB0) y en cada vuelta se pasan a la pantalla los 32 de la izquierda. Por la derecha, fuera de la vista, entra el decorado.
; ----------------------------------------------------------------------
arranca_juego:
	call arranca		;b5a4   ; pila nueva, RAM en la pagina 1 e interrupcion propia
	call prepara_pantalla		;b5a7   ; borra la pantalla y prepara la tabla de medio byte (0x6300)
partida_nueva:
	call menu		;b5aa   ; el menu; vuelve al elegir JUGAR
	ld hl,00000h		;b5ad
	ld (0d0b7h),hl		;b5b0   ; el recorrido, desde el principio
	call prepara_tiempo		;b5b3   ; el tiempo, a 2:30:0
	ld a,005h		;b5b6   ; cinco vidas
	ld (0bcb2h),a		;b5b8   ; a vidas
	ld (0bcb0h),a		;b5bb   ; y queda tiempo: vale con que no sea cero
	xor a			;b5be
	ld (0cf3dh),a		;b5bf   ; el rotulo de la fase, por enseniar
	ld (0b6cch),a		;b5c2   ; sin acabar
	ld (0d741h),a		;b5c5   ; el primer volcado encendera la pantalla
	call borra_puntos		;b5c8   ; puntos a cero
vida_nueva:
	call prepara_fase		;b5cb   ; la fase en la que estaba, desde su principio
	call prepara_sonidos		;b5ce   ; los sonidos
	call vacia_lista		;b5d1   ; nada que deshacer
	call prepara_protagonista		;b5d4   ; el protagonista
	call pinta_vidas		;b5d7   ; las vidas que quedan
	call pinta_puntos		;b5da   ; los puntos
	call pinta_energia		;b5dd   ; las siete bolas de energia
	ld a,(0bcb2h)		;b5e0   ; vidas
	or a			;b5e3
	jr z,final_partida		;b5e4   ; sin vidas: A = 0, GAME  OVER

; ----------------------------------------------------------------------
; Una vuelta: volcar, deshacer lo dibujado, mover y dibujar otra vez, y contar el tiempo
; ----------------------------------------------------------------------
bucle:
	call vuelca		;b5e6   ; el bufer, a la pantalla
	ld a,(0d741h)		;b5e9
	and a			;b5ec
	call z,apunta_y_enciende		;b5ed   ; la primera vez, enciende la pantalla
	call deshace		;b5f0   ; repone lo que habia debajo de las figuras
	xor a			;b5f3
	ld (0d22ch),a		;b5f4   ; a haCorrido
	call protagonista		;b5f7   ; lee las teclas y mueve y dibuja al protagonista; si avanza, corre el decorado
	call bala		;b5fa   ; la bala
	call pistola_vuela		;b5fd   ; la pistola que ha saltado por el aire
	call enemigos		;b600   ; los enemigos
	call golpes		;b603   ; los golpes, de unos y de otros
	call cuenta_tiempo		;b606   ; el tiempo
	call rotulo_fase		;b609   ; el rotulo FASE 1, 2 o 3
	ld a,(0d22ch)		;b60c   ; haCorrido
	or a			;b60f
	call z,espera_fija		;b610   ; si el decorado no ha corrido, espera un rato fijo
	ld hl,(0ba95h)		;b613   ; columnaProta
	ld de,003b8h		;b616   ; la columna 0x3B8 es el final del recorrido
	call compara_hl_de		;b619   ; columnaProta con la columna 0x3B8
	jp z,recorrido_acabado		;b61c   ; primera parte acabada
	ld a,(0be2eh)		;b61f   ; pausa?
	call mira_tecla		;b622
	call z,pausa_juego		;b625   ; si esta pulsada
	ld a,(0be2fh)		;b628   ; abandonar?
	call mira_tecla		;b62b
	ld a,000h		;b62e   ; A = 0: GAME  OVER
	jr z,final_partida		;b630   ; si esta pulsada: a final_partida
	ld hl,0b6cdh		;b632   ; una vuelta mas; este contador no lo lee nadie
	inc (hl)			;b635   ; da la vuelta cada 256
	ld a,(0bcb0h)		;b636   ; quedaTiempo
	or a			;b639
	ld a,001h		;b63a   ; se ha acabado el tiempo?
	jr z,final_partida		;b63c   ; A = 1: SE ACABO EL TIEMPO
	ld a,(0ba9ah)		;b63e   ; el bit 7 lo pone la caida del protagonista cuando acaba
	rla			;b641
	jr nc,bucle		;b642   ; a bucle
	ld hl,0bcb2h		;b644   ; vidas
	dec (hl)			;b647   ; una vida menos
	jr vida_nueva		;b648   ; a empezar la fase otra vez

; ----------------------------------------------------------------------
; Llena con ceros las trece filas de la ventana de juego
; ----------------------------------------------------------------------
borra_ventana:
	ld hl,00000h		;b64a   ; desde la esquina
	ld (0f975h),hl		;b64d   ; a el valor (o la columna)
	ld hl,00068h		;b650   ; 104 lineas
	ld (0f97dh),hl		;b653   ; a el alto
	ld hl,00020h		;b656   ; 32 caracteres
	ld (0f97fh),hl		;b659   ; a el ancho
	call borra_pieza		;b65c
	ret			;b65f

; ----------------------------------------------------------------------
; Entra con A: 0, GAME  OVER; otra cosa, SE ACABO EL TIEMPO
; ----------------------------------------------------------------------
final_partida:
	push af			;b660
	call guarda_marcador		;b661   ; guarda el marcador, que en la cinta esta donde ahora se guardan los trozos tapados
	call borra_ventana		;b664
	pop af			;b667
	and a			;b668
	jr nz,final_por_tiempo		;b669
	ld hl,0be45h		;b66b   ; GAME  OVER
	jr final_mensaje		;b66e
final_por_tiempo:
	ld hl,0be52h		;b670   ; SE ACABO EL TIEMPO
final_mensaje:
	call escribe_texto		;b673
	call espera_tecla_lib		;b676   ; espera una tecla
	call cls		;b679
	xor a			;b67c   ; letras sin resaltar
	ld (0bcb1h),a		;b67d   ; a brilloLetra
	ld a,(0b6cch)		;b680   ; ha llegado al final del recorrido?
	or a			;b683
	jr z,al_menu		;b684   ; si hayClave es 0
	ld hl,0b69ah		;b686   ; LA CLAVE ES 11423
	call escribe_texto		;b689   ; textoClave
	ld a,0ffh		;b68c   ; una pausa larga antes de aceptar la tecla
	call pausa_veces		;b68e
	call espera_tecla_lib		;b691
	call cls		;b694
al_menu:
	jp partida_nueva		;b697

; ----------------------------------------------------------------------
; DATOS textoClave: LA CLAVE ES 11423, en la fila 10, columna 8. Los textos
;   llevan delante la fila y la columna, y acaban en 0
;   0xb69a..0xb6ae  (20 bytes)
DATA_textoClave:
	defb 00ah,008h	; b69a
	defb 04ch,041h,020h,043h,04ch,041h,056h,045h,020h,045h,053h,020h,031h,031h,034h,032h,033h,000h	; b69c  LA CLAVE ES 11423.

; ======================================================================
; CODIGO 0xb6ae..0xb6cc  (30 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; El tiempo que queda se cambia por puntos: 200 cada cuatro vueltas
; ----------------------------------------------------------------------
recorrido_acabado:
	ld a,(0bcb0h)		;b6ae   ; quedaTiempo
	or a			;b6b1
	jr nz,prima_de_tiempo		;b6b2   ; queda tiempo
	cpl			;b6b4   ; apunta que hay clave que dar
	ld (0b6cch),a		;b6b5   ; a hayClave
	call espera_tecla_lib		;b6b8   ; espera una tecla. Vuelve con su letra en A, y con ella elige 0xB660 el mensaje: con casi todas sale SE ACABO EL TIEMPO
	jr $-91		;b6bb   ; a final_partida
prima_de_tiempo:
	call cuenta_tiempo		;b6bd   ; una vuelta menos de tiempo
	ld hl,00002h		;b6c0   ; 200 puntos
	ld a,(0bbcbh)		;b6c3   ; cuentaDecima
	or a			;b6c6
	call z,suma_puntos		;b6c7   ; cada vez que la cuenta de la decima pasa por cero
	jr recorrido_acabado		;b6ca

; ----------------------------------------------------------------------
; DATOS hayClave: Con 0xFF, se ha llegado al final y al acabar se da la clave
;   0xb6cc..0xb6cd  (1 bytes)
DATA_hayClave:
	defb 000h	; b6cc

; ----------------------------------------------------------------------
; DATOS vueltas: Cuenta las vueltas del bucle, de 0 a 255. Nadie la lee
;   0xb6cd..0xb6ce  (1 bytes)
DATA_vueltas:
	defb 000h	; b6cd

; ======================================================================
; CODIGO 0xb6ce..0xb8f8  (554 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; La pausa: soltar la tecla, pulsarla y volver a soltarla
; ----------------------------------------------------------------------
pausa_juego:
	ld a,(0be2eh)		;b6ce
	call mira_tecla		;b6d1
	jr z,pausa_juego		;b6d4   ; si esta pulsada
pausa_pulsar:
	ld a,(0be2eh)		;b6d6
	call mira_tecla		;b6d9
	jr nz,pausa_pulsar		;b6dc   ; si no esta pulsada
pausa_soltar:
	ld a,(0be2eh)		;b6de
	call mira_tecla		;b6e1
	jr z,pausa_soltar		;b6e4   ; si esta pulsada
	ret			;b6e6

; ----------------------------------------------------------------------
; Una bola por cada golpe que se puede aguantar, hasta siete
; ----------------------------------------------------------------------
pinta_energia:
	push hl			;b6e7
	ld hl,01311h		;b6e8   ; fila 17, columna 19
	ld (04102h),hl		;b6eb   ; a fila del cursor
	xor a			;b6ee
	ld (0bcb1h),a		;b6ef   ; a brilloLetra
	ld a,(0ba9ah)		;b6f2   ; energiaProta
	cp 008h		;b6f5   ; un numero negativo no se pinta
	jr nc,pinta_energia_fin		;b6f7   ; si energiaProta >= 8
	ld b,007h		;b6f9   ; siete sitios
	ld c,02ah		;b6fb   ; el asterisco de este juego de letras es una bola
pinta_energia_una:
	or a			;b6fd   ; ya no quedan bolas que pintar
	jr nz,pinta_energia_pon		;b6fe
	ld c,020h		;b700   ; el resto, espacios
pinta_energia_pon:
	dec a			;b702   ; una menos
	push af			;b703
	ld a,c			;b704
	call escribe_letra		;b705
	pop af			;b708
	djnz pinta_energia_una		;b709   ; 7 veces
pinta_energia_fin:
	pop hl			;b70b
	ret			;b70c

; ----------------------------------------------------------------------
; ===== EL PROTAGONISTA =====
; Cada accion es un guion: una fila por vuelta con la figura, lo que se mueve en horizontal y lo que sube o baja. Mientras dura no se
; miran las teclas. La 1 y la 2 andan; 3, agacharse; 4 a 6, saltar; 7 a 10, golpes; 11 a 13, patadas; de 14 en adelante, lo que le hacen.
; ----------------------------------------------------------------------
protagonista:
	call tecla_golpe		;b70d
	jr z,protagonista_patada		;b710   ; si se pulsa golpear
	xor a			;b712   ; suelta la tecla de golpear
	ld (0ba9eh),a		;b713   ; a golpePulsado
protagonista_patada:
	call tecla_patada		;b716
	jr z,protagonista_alarga		;b719   ; si se pulsa la patada
	xor a			;b71b   ; suelta la de patada
	ld (0ba9fh),a		;b71c   ; a patadaPulsada
protagonista_alarga:
	ld hl,(0ba9bh)		;b71f   ; pGuion
	ld de,0b95dh		;b722   ; el guion del salto hacia delante, cuando le quedan las seis ultimas filas
	call compara_hl_de		;b725   ; pGuion con la columna 0xB95D
	jr nz,protagonista_elige		;b728   ; si pGuion no es 47453
	call tecla_patada		;b72a   ; con la patada apretada, el salto es mas largo
	jr nz,protagonista_elige		;b72d   ; si no se pulsa la patada
	ld hl,0b96fh		;b72f   ; sigue por las filas de 0xB96F, que dan patada
	ld (0ba9bh),hl		;b732   ; a pGuion
protagonista_elige:
	ld a,(0ba9dh)		;b735   ; accion
	or a			;b738
	jp nz,accion_forzada		;b739   ; con una accion a medias, no se elige otra
	call tecla_golpe		;b73c   ; se golpea?
	jr nz,mira_patada		;b73f   ; si no se pulsa golpear: a mira_patada
	ld a,(0ba9eh)		;b741   ; golpePulsado
	or a			;b744
	jr nz,mira_patada		;b745   ; una vez por pulsacion
	inc a			;b747
	ld (0ba9eh),a		;b748   ; a golpePulsado
	call tecla_abajo		;b74b   ; abajo a la vez?
	jr nz,golpe_hacia_donde		;b74e   ; si no se pulsa abajo
	ld a,001h		;b750   ; golpea agachado
	ld (0baa0h),a		;b752   ; a agachado
golpe_hacia_donde:
	call tecla_izquierda		;b755
	ld a,009h		;b758   ; izquierda: golpe hacia atras, el 9
	jr z,golpe_agachado		;b75a   ; si se pulsa izquierda
	ld a,007h		;b75c   ; el 7, hacia delante
golpe_agachado:
	ld e,a			;b75e
	ld a,(0baa0h)		;b75f   ; agachado
	or a			;b762
	ld a,e			;b763
	jr z,empieza_accion		;b764   ; si agachado es 0: a empieza_accion
	inc a			;b766   ; agachado, el siguiente: 8 o 10
	jr empieza_accion		;b767   ; a empieza_accion
mira_patada:
	call tecla_patada		;b769
	jr nz,mira_salto		;b76c   ; si no se pulsa la patada
	ld a,(0ba9fh)		;b76e   ; patadaPulsada
	or a			;b771
	jr nz,mira_salto		;b772   ; una vez por pulsacion
	inc a			;b774
	ld (0ba9fh),a		;b775   ; a patadaPulsada
	call tecla_arriba		;b778
	ld a,00dh		;b77b   ; arriba y patada: la patada en el aire, el 13
	jr z,patada_ya		;b77d   ; si se pulsa arriba
	call tecla_derecha		;b77f
	ld a,00ch		;b782   ; derecha: la patada alta, el 12
	jr z,patada_ya		;b784   ; si se pulsa derecha
	ld a,00bh		;b786   ; la patada corta, el 11
patada_ya:
	jr empieza_accion		;b788   ; a empieza_accion
mira_salto:
	call tecla_arriba		;b78a
	jr nz,mira_andar		;b78d   ; si no se pulsa arriba
	call tecla_derecha		;b78f
	ld a,005h		;b792   ; arriba y derecha: salto hacia delante
	jr z,salto_ya		;b794   ; si se pulsa derecha
	call tecla_izquierda		;b796
	ld a,006h		;b799   ; arriba e izquierda: salto hacia atras
	jr z,salto_ya		;b79b   ; si se pulsa izquierda
	ld a,004h		;b79d   ; salto en el sitio
salto_ya:
	jr empieza_accion		;b79f
mira_andar:
	call tecla_abajo		;b7a1
	ld a,003h		;b7a4   ; agacharse
	jr z,empieza_accion		;b7a6   ; si se pulsa abajo
	call tecla_derecha		;b7a8
	ld a,001h		;b7ab   ; andar
	jr z,empieza_accion		;b7ad   ; si se pulsa derecha
	call tecla_izquierda		;b7af
	ld a,002h		;b7b2   ; andar hacia atras
	jr z,empieza_accion		;b7b4   ; si se pulsa izquierda
	xor a			;b7b6   ; nada

; ----------------------------------------------------------------------
; A, el numero de la accion: busca su guion y mira si es de las que se hacen agachado
; ----------------------------------------------------------------------
empieza_accion:
	ld (0ba9dh),a		;b7b7   ; a accion
	push af			;b7ba
	ld hl,0b8f8h		;b7bb   ; guionesProtagonista
	call busca_guion		;b7be   ; el principio de su guion
	ld (0ba9bh),hl		;b7c1   ; a pGuion
	pop af			;b7c4
	or a			;b7c5
	jr z,accion_forzada		;b7c6
	cp 003h		;b7c8   ; agachado
	jr z,empieza_postura		;b7ca
	cp 008h		;b7cc   ; golpe agachado
	jr z,empieza_postura		;b7ce
	cp 00ah		;b7d0   ; golpe agachado hacia atras
	jr z,empieza_postura		;b7d2
	cp 010h		;b7d4   ; encajar un golpe agachado
	jr z,empieza_postura		;b7d6
	xor a			;b7d8
empieza_postura:
	ld (0baa0h),a		;b7d9   ; a agachado
accion_forzada:
	ld a,(0c80dh)		;b7dc   ; lo que le obliga a hacer un enemigo que lo sujeta: 17 o 18
	ld e,a			;b7df
	or a			;b7e0
	jr z,dibuja_protagonista		;b7e1   ; si accionForzada es 0
	ld a,(0ba9dh)		;b7e3   ; accion
	ld c,a			;b7e6
	cp 011h		;b7e7   ; si ya lo sujetan o esta cayendo, no hay nada que cambiar
	jr nc,dibuja_protagonista		;b7e9   ; si accion >= 17
	ld a,e			;b7eb   ; el gigante no deja hacer nada
	cp 012h		;b7ec
	jr z,empieza_accion		;b7ee   ; si accionForzada es 18: a empieza_accion
	ld a,c			;b7f0   ; pero de quien lo agarra por detras se suelta con un golpe hacia atras
	cp 009h		;b7f1
	jr z,dibuja_protagonista		;b7f3   ; si accion es 9
	cp 00ah		;b7f5
	jr z,dibuja_protagonista		;b7f7   ; si accion es 10
	ld a,e			;b7f9
	jr empieza_accion		;b7fa   ; a empieza_accion
dibuja_protagonista:
	ld a,(0ba9dh)		;b7fc   ; accion
	or a			;b7ff
	ld a,(0ba94h)		;b800   ; sin accion, la ultima figura
	jr z,pinta_protagonista		;b803   ; si accion es 0: a pinta_protagonista
	ld hl,(0ba9bh)		;b805   ; pGuion
	ld a,(hl)			;b808   ; figura y marcas
	inc hl			;b809
	ld e,(hl)			;b80a   ; lo que avanza
	inc hl			;b80b
	ld d,(hl)			;b80c   ; lo que sube
	inc hl			;b80d
	ld (0ba9bh),hl		;b80e   ; a pGuion
	push af			;b811
	ld a,(0ba99h)		;b812   ; alturaProta
	add a,d			;b815   ; la altura nueva
	ld (0ba99h),a		;b816   ; la altura
	xor a			;b819
	bit 7,e		;b81a   ; extiende el signo de lo que avanza
	jr z,mueve_protagonista		;b81c
	cpl			;b81e
mueve_protagonista:
	ld d,a			;b81f
	ld hl,(0ba95h)		;b820   ; columnaProta
	add hl,de			;b823
	ld (0ba95h),hl		;b824   ; a columnaProta
	call limita_protagonista		;b827   ; donde puede estar, y si hay que correr el decorado
	pop af			;b82a
	bit 7,a		;b82b   ; bit 7: ultima fila del guion
	res 7,a		;b82d
	jr z,mira_si_golpea		;b82f
	push af			;b831   ; una fila mas y sigue la misma accion
	and 01fh		;b832
	ld (0ba94h),a		;b834   ; a figuraProta
	ld a,(0ba9dh)		;b837   ; accion
	and 07fh		;b83a
	cp 013h		;b83c   ; el 19 es la caida del que muere
	ld a,0ffh		;b83e
	jr nz,accion_acabada		;b840
	ld (0ba9ah),a		;b842   ; y al acabar se pierde la vida
accion_acabada:
	xor a			;b845
	ld (0ba9dh),a		;b846   ; a accion
	pop af			;b849
mira_si_golpea:
	bit 6,a		;b84a   ; bit 6: en esta fila da el golpe, y detras va donde
	res 6,a		;b84c
	jr z,pinta_protagonista		;b84e
	ld hl,(0ba9bh)		;b850   ; pGuion
	ld c,(hl)			;b853   ; columna del golpe
	inc hl			;b854
	ld b,(hl)			;b855   ; y altura
	inc hl			;b856
	ld (0ba9bh),hl		;b857   ; a pGuion
	push af			;b85a
	ld de,(0ba95h)		;b85b   ; columnaProta
	call columna_en_ventana		;b85f   ; donde cae en la ventana columnaProta
	ld a,(0ba99h)		;b862   ; alturaProta
	add a,b			;b865
	ld h,a			;b866
	ld a,e			;b867   ; columna
	add a,c			;b868   ; las suma a las del protagonista
	ld l,a			;b869
	ld (0ba97h),hl		;b86a   ; a sitioGolpe
	ld a,0ffh		;b86d   ; un golpe que comprobar
	ld (0c82fh),a		;b86f   ; a golpeProta
	pop af			;b872
pinta_protagonista:
	push af			;b873
	ld de,(0ba95h)		;b874   ; columnaProta
	call columna_en_ventana		;b878   ; donde cae en la ventana columnaProta
	ld a,(0ba99h)		;b87b   ; alturaProta
	ld d,a			;b87e
	pop af			;b87f
	bit 5,a		;b880   ; bit 5: en esta fila no se ve
	res 5,a		;b882
	ld hl,(0cb69h)		;b884   ; la direccion de la rutina que pinta, escrita dentro de su call
	push hl			;b887
	jr z,pinta_protagonista_ya		;b888
	ld hl,0cf3fh		;b88a   ; la cambia por la de un ret: parpadeo
	ld (0cb69h),hl		;b88d   ; escribe dentro de la instruccion de 0xCB68
pinta_protagonista_ya:
	call dibuja_figura		;b890
	pop hl			;b893
	ld (0cb69h),hl		;b894   ; escribe dentro de la instruccion de 0xCB68
	ret			;b897

; ----------------------------------------------------------------------
; El protagonista anda entre las columnas 0 y 56 de la ventana. De la 32 en adelante el decorado corre una columna por vuelta
; ----------------------------------------------------------------------
limita_protagonista:
	ex de,hl			;b898
	call columna_en_ventana		;b899
	cp 040h		;b89c   ; mas de 64: se ha salido por la izquierda
	jr nc,limite_izquierdo		;b89e   ; si la columna en la ventana >= 64
	cp 039h		;b8a0   ; menos de 57
	jr c,limite_corre		;b8a2   ; si la columna en la ventana < 57
	ld a,008h		;b8a4   ; se queda en la 56
	jr limite_pon		;b8a6
limite_izquierdo:
	ld a,040h		;b8a8   ; y en la 0
	jr limite_pon		;b8aa
limite_corre:
	cp 020h		;b8ac   ; desde la mitad, corre el decorado
	call nc,corre_decorado		;b8ae
	ret			;b8b1
limite_pon:
	ld hl,(0d0b7h)		;b8b2   ; su sitio en el recorrido, a E columnas de la que entra por la derecha
	ld e,a			;b8b5
	ld d,000h		;b8b6
	and a			;b8b8   ; sin acarreo, para restar
	sbc hl,de		;b8b9   ; a cuantas columnas de la 64
	ld (0ba95h),hl		;b8bb   ; a columnaProta
	ret			;b8be
tecla_golpe:
	ld a,(0be2ch)		;b8bf
	call mira_tecla		;b8c2
	ret z			;b8c5   ; si esta pulsada
	ld a,048h		;b8c6   ; el boton del mando golpea siempre, sea cual sea la tecla elegida
	jp mira_tecla		;b8c8   ; la tecla 72
tecla_patada:
	ld a,(0be2dh)		;b8cb
	jp mira_tecla		;b8ce
tecla_arriba:
	ld a,(0be28h)		;b8d1   ; teclas
	jp mira_tecla		;b8d4
tecla_abajo:
	ld a,(0be29h)		;b8d7
	jp mira_tecla		;b8da
tecla_izquierda:
	ld a,(0be2ah)		;b8dd
	jp mira_tecla		;b8e0
tecla_derecha:
	ld a,(0be2bh)		;b8e3
	jp mira_tecla		;b8e6

; ----------------------------------------------------------------------
; DE, una columna del recorrido; devuelve en E y en A la de la ventana. La que entra por la derecha es la 64
; ----------------------------------------------------------------------
columna_en_ventana:
	ld hl,(0d0b7h)		;b8e9   ; columnaRecorrido
	and a			;b8ec   ; sin acarreo, para restar
	sbc hl,de		;b8ed
	ld a,040h		;b8ef   ; 64 menos lo que los separa
	sub l			;b8f1
	jr nc,columna_en_ventana_fin		;b8f2
	add a,050h		;b8f4   ; pasada la 64: el bufer tiene 80
columna_en_ventana_fin:
	ld e,a			;b8f6
	ret			;b8f7

; ----------------------------------------------------------------------
; DATOS guionesProtagonista: Los guiones de las 19 acciones
;   0xb8f8..0xb91e  (38 bytes)
DATA_guionesProtagonista:
	defw 0b91eh,0b927h,0b930h,0b933h,0b951h,0b983h,0b995h,0b9a9h	; b8f8
	defw 0b9b7h,0b9cbh,0b9d9h,0b9edh,0ba01h,0ba21h,0ba2dh,0ba39h	; b908
	defw 0ba42h,0ba45h,0ba48h	; b918

; ----------------------------------------------------------------------
; DATOS guionesProtagonistaDatos: Los guiones: figura (bit 5, no se ve; bit 6,
;   golpea, y siguen dos bytes con el sitio; bit 7, la ultima), lo que avanza
;   y lo que sube
;   0xb91e..0xba69  (331 bytes)
DATA_guionesProtagonistaDatos:
	defb 000h,001h,000h,001h,001h,000h,082h,001h,000h	; b91e  .........
	defb 001h,0ffh,000h,000h,0ffh,000h,082h,0ffh,000h	; b927  .........
	defb 086h,000h,000h,00ch,000h,0f8h,00ch,000h,0fah	; b930  .........
	defb 00ch,000h,0fch,00ch,000h,0feh,00ch,000h,000h	; b939  .........
	defb 00ch,000h,002h,00ch,000h,004h,00ch,000h,006h	; b942  .........
	defb 00ch,000h,008h,082h,000h,000h,00ch,001h,0f8h	; b94b  .........
	defb 00ch,001h,0fah,00ch,001h,0fch,00ch,001h,0feh	; b954  .........
	defb 00ch,001h,000h,00ch,001h,002h,00ch,001h,004h	; b95d  .........
	defb 00ch,001h,006h,00ch,001h,008h,082h,000h,000h	; b966  .........
	defb 04dh,001h,000h,010h,020h,00dh,000h,002h,00dh	; b96f  M... ....
	defb 000h,004h,00dh,000h,006h,00ch,000h,008h,082h	; b978  .........
	defb 000h,000h,00ch,0feh,0fch,00ch,0feh,0feh,00ch	; b981  .........
	defb 0feh,000h,00ch,0feh,002h,00ch,0feh,004h,082h	; b98a  .........
	defb 000h,000h,002h,000h,000h,003h,000h,000h,045h	; b993  ........E
	defb 000h,000h,00ch,00ch,005h,000h,000h,003h,000h	; b99c  .........
	defb 000h,082h,000h,000h,006h,000h,000h,048h,000h	; b9a5  .......H.
	defb 000h,00ch,014h,008h,000h,000h,086h,000h,000h	; b9ae  .........
	defb 002h,000h,000h,003h,000h,000h,044h,000h,000h	; b9b7  ......D..
	defb 0fdh,00eh,004h,000h,000h,003h,000h,000h,082h	; b9c0  .........
	defb 000h,000h,006h,000h,000h,047h,000h,000h,0fdh	; b9c9  .....G...
	defb 016h,007h,000h,000h,086h,000h,000h,00eh,003h	; b9d2  .........
	defb 000h,00eh,000h,000h,050h,001h,000h,011h,00ch	; b9db  ....P....
	defb 010h,000h,000h,00eh,0ffh,000h,082h,0fdh,000h	; b9e4  .........
	defb 00eh,003h,000h,00eh,000h,000h,04fh,001h,000h	; b9ed  ......O..
	defb 011h,020h,00fh,000h,000h,00eh,0ffh,000h,082h	; b9f6  . .......
	defb 0fdh,000h,00ch,000h,0f0h,00ch,000h,0f6h,00ch	; b9ff  .........
	defb 001h,0f8h,00dh,001h,0fch,04dh,000h,000h,010h	; ba08  .....M...
	defb 020h,00dh,000h,000h,00dh,000h,004h,00ch,000h	; ba11   ........
	defb 008h,00ch,000h,00ah,082h,000h,010h,009h,0ffh	; ba1a  .........
	defb 000h,009h,0ffh,000h,009h,0ffh,000h,080h,0ffh	; ba23  .........
	defb 000h,00ah,0ffh,000h,00ah,0ffh,000h,00ah,0ffh	; ba2c  .........
	defb 000h,080h,0ffh,000h,00bh,0ffh,000h,00bh,0ffh	; ba35  .........
	defb 000h,086h,000h,000h,089h,000h,000h,08ah,000h	; ba3e  .........
	defb 000h,002h,000h,000h,022h,000h,000h,002h,000h	; ba47  ...."....
	defb 000h,022h,000h,000h,002h,000h,000h,022h,000h	; ba50  .".....".
	defb 000h,002h,000h,000h,022h,000h,000h,002h,000h	; ba59  ...."....
	defb 000h,022h,000h,000h,082h,000h,000h	; ba62

; ======================================================================
; CODIGO 0xba69..0xba94  (43 bytes)
; ======================================================================


prepara_protagonista:
	ld hl,(0d0b7h)		;ba69   ; en la columna 8 de la ventana
	ld de,00038h		;ba6c   ; ocho columnas por delante del borde izquierdo
	and a			;ba6f   ; sin acarreo, para restar
	sbc hl,de		;ba70
	ld (0ba95h),hl		;ba72   ; a columnaProta
	ld a,020h		;ba75   ; a la altura del suelo
	ld (0ba99h),a		;ba77   ; a alturaProta
	ld a,002h		;ba7a   ; la figura de estar parado
	ld (0ba94h),a		;ba7c   ; a figuraProta
	xor a			;ba7f
	ld (0ba9dh),a		;ba80   ; a accion
	ld (0c82fh),a		;ba83   ; a golpeProta
	ld (0baa0h),a		;ba86   ; a agachado
	ld l,a			;ba89
	ld h,a			;ba8a
	ld (0ba97h),hl		;ba8b   ; a sitioGolpe
	ld a,007h		;ba8e   ; aguanta siete golpes
	ld (0ba9ah),a		;ba90   ; a energiaProta
	ret			;ba93

; ----------------------------------------------------------------------
; DATOS figuraProta: La figura de estar parado
;   0xba94..0xba95  (1 bytes)
DATA_figuraProta:
	defb 000h	; ba94

; ----------------------------------------------------------------------
; DATOS columnaProta: Su columna en el recorrido
;   0xba95..0xba97  (2 bytes)
DATA_columnaProta:
	defb 000h,000h	; ba95

; ----------------------------------------------------------------------
; DATOS sitioGolpe: Donde ha caido su golpe: columna y altura
;   0xba97..0xba99  (2 bytes)
DATA_sitioGolpe:
	defb 000h,000h	; ba97

; ----------------------------------------------------------------------
; DATOS alturaProta: La linea de arriba de la figura. En el suelo, 32
;   0xba99..0xba9a  (1 bytes)
DATA_alturaProta:
	defb 000h	; ba99

; ----------------------------------------------------------------------
; DATOS energiaProta: Golpes que aguanta. 0xFF: ha muerto
;   0xba9a..0xba9b  (1 bytes)
DATA_energiaProta:
	defb 000h	; ba9a

; ----------------------------------------------------------------------
; DATOS pGuion: Por donde va el guion de la accion
;   0xba9b..0xba9d  (2 bytes)
DATA_pGuion:
	defb 000h,000h	; ba9b

; ----------------------------------------------------------------------
; DATOS accion: La accion que esta haciendo: 0, ninguna
;   0xba9d..0xba9e  (1 bytes)
DATA_accion:
	defb 000h	; ba9d

; ----------------------------------------------------------------------
; DATOS golpePulsado: Ya ha golpeado con esta pulsacion
;   0xba9e..0xba9f  (1 bytes)
DATA_golpePulsado:
	defb 000h	; ba9e

; ----------------------------------------------------------------------
; DATOS patadaPulsada: Lo mismo con la patada
;   0xba9f..0xbaa0  (1 bytes)
DATA_patadaPulsada:
	defb 000h	; ba9f

; ----------------------------------------------------------------------
; DATOS agachado: Distinto de cero: esta agachado
;   0xbaa0..0xbaa1  (1 bytes)
DATA_agachado:
	defb 000h	; baa0

; ======================================================================
; CODIGO 0xbaa1..0xbac5  (36 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; A, el numero del sonido. El bit 7 de su direccion dice en cual de las dos voces suena
; ----------------------------------------------------------------------
toca_sonido:
	add a,a			;baa1
	push hl			;baa2
	ld hl,0bac5h		;baa3   ; sonidos
	call suma_a_hl		;baa6   ; el dato que toca de sonidos
	ld a,(hl)			;baa9   ; HL = la palabra que hay ahi
	inc hl			;baaa
	ld h,(hl)			;baab
	ld l,a			;baac
	bit 7,h		;baad
	res 7,h		;baaf
	jr z,toca_en_voz_b		;bab1
	ld (0d33ch),hl		;bab3   ; a pVozA
	xor a			;bab6
	ld (0d341h),a		;bab7   ; a esperaVozA
	pop hl			;baba
	ret			;babb
toca_en_voz_b:
	ld (0d33eh),hl		;babc   ; a pVozB
	xor a			;babf
	ld (0d342h),a		;bac0   ; a esperaVozB
	pop hl			;bac3
	ret			;bac4

; ----------------------------------------------------------------------
; DATOS sonidos: Los ocho sonidos. El 2 y el 7 no los pide nadie; el 7 esta
;   vacio
;   0xbac5..0xbad5  (16 bytes)
DATA_sonidos:
	defw 0e400h,06426h,06464h,06472h,0648ch,064a6h,064d0h,064e0h	; bac5

; ======================================================================
; CODIGO 0xbad5..0xbafd  (40 bytes)
; ======================================================================


pinta_marcador:
	call apaga_pantalla		;bad5   ; con la pantalla apagada
	ld hl,042b2h		;bad8   ; el dibujo del marcador, de la fila 13 a la 23
	ld de,00d00h		;badb
	ld bc,00b00h		;bade   ; 2.816 bytes: once filas
	call 0005ch		;bae1   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld de,04150h		;bae4   ; y sus colores, uno por caracter
	ld hl,02d00h		;bae7
	ld bc,00160h		;baea   ; once filas de 32
	call pinta_colores		;baed
	ld hl,0bafdh		;baf0   ; los dos ceros fijos de los puntos
	call escribe_texto		;baf3   ; textoCerosPuntos
	ld hl,0bb02h		;baf6   ; y los de las vidas
	call escribe_texto		;baf9   ; textoCerosVidas
	ret			;bafc

; ----------------------------------------------------------------------
; DATOS textoCerosPuntos: Dos ceros en la fila 17, columna 10
;   0xbafd..0xbb02  (5 bytes)
DATA_textoCerosPuntos:
	defb 011h,00ah	; bafd
	defb 030h,030h,000h	; baff

; ----------------------------------------------------------------------
; DATOS textoCerosVidas: Dos ceros en la fila 19, columna 23
;   0xbb02..0xbb07  (5 bytes)
DATA_textoCerosVidas:
	defb 013h,017h	; bb02
	defb 030h,030h,000h	; bb04

; ======================================================================
; CODIGO 0xbb07..0xbb65  (94 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; Cada color, a las ocho lineas de su caracter. DE, los colores, con el formato del Spectrum; HL, la VRAM; BC, cuantos
; ----------------------------------------------------------------------
pinta_colores:
	ld a,0c9h		;bb07   ; un ret detras de poner la direccion: 0xD561 solo la coloca
	ld (0d56eh),a		;bb09   ; escribe dentro de la instruccion de 0xD56E
	ld (0f977h),hl		;bb0c   ; a el puntero
	call vpoke		;bb0f
	ld a,03ah		;bb12   ; y la instruccion que habia
	ld (0d56eh),a		;bb14   ; escribe dentro de la instruccion de 0xD56E
pinta_color:
	ld a,(de)			;bb17
	call color_spectrum		;bb18   ; al del MSX
	ld (0f975h),a		;bb1b   ; a el valor (o la columna)
	push bc			;bb1e
	ld b,008h		;bb1f   ; ocho lineas
pinta_color_linea:
	call vpoke_2		;bb21
	djnz pinta_color_linea		;bb24   ; 8 veces
	pop bc			;bb26
	inc de			;bb27
	dec bc			;bb28
	ld a,b			;bb29
	or c			;bb2a
	jr nz,pinta_color		;bb2b
	ret			;bb2d

; ----------------------------------------------------------------------
; Del byte de color del Spectrum (brillo en el bit 6, fondo en los bits 3 a 5 y tinta en los 0 a 2) al del MSX
; ----------------------------------------------------------------------
color_spectrum:
	push bc			;bb2e
	ld b,a			;bb2f
	rra			;bb30   ; el fondo
	rra			;bb31
	rra			;bb32
	and 007h		;bb33
	inc a			;bb35
	push hl			;bb36
	ld hl,color_spectrum_fin		;bb37   ; la tabla, dos bytes por color: normal y con brillo
color_spectrum_fondo:
	inc hl			;bb3a
	inc hl			;bb3b
	dec a			;bb3c
	jp nz,color_spectrum_fondo		;bb3d
	bit 6,b		;bb40   ; con brillo, el segundo
	jp z,color_spectrum_tinta		;bb42
	inc hl			;bb45
color_spectrum_tinta:
	ld c,(hl)			;bb46
	ld a,b			;bb47   ; ahora la tinta
	and 007h		;bb48
	inc a			;bb4a
	ld hl,color_spectrum_fin		;bb4b
color_spectrum_busca:
	inc hl			;bb4e
	inc hl			;bb4f
	dec a			;bb50
	jp nz,color_spectrum_busca		;bb51
	bit 6,b		;bb54
	jp z,color_spectrum_junta		;bb56
	inc hl			;bb59
color_spectrum_junta:
	ld a,(hl)			;bb5a
	rla			;bb5b   ; la tinta, arriba
	rla			;bb5c   ; a los cuatro bits de arriba
	rla			;bb5d
	rla			;bb5e
	and 0f0h		;bb5f
	or c			;bb61
	pop hl			;bb62
color_spectrum_fin:
	pop bc			;bb63
	ret			;bb64

; ----------------------------------------------------------------------
; DATOS tablaColores: Los ocho colores del Spectrum en el MSX, sin brillo y
;   con el: negro, azul, rojo, magenta, verde, cian, amarillo y blanco
;   0xbb65..0xbb75  (16 bytes)
DATA_tablaColores:
	defb 001h,001h	; bb65
	defb 004h,004h	; bb67
	defb 006h,008h	; bb69
	defb 00dh,00dh	; bb6b
	defb 00ch,002h	; bb6d
	defb 007h,007h	; bb6f
	defb 00ah,00bh	; bb71
	defb 00fh,00fh	; bb73

; ======================================================================
; CODIGO 0xbb75..0xbb94  (31 bytes)
; ======================================================================


guarda_marcador:
	ld hl,00d00h		;bb75   ; de la VRAM a 0x42B2, para la partida siguiente
	ld de,042b2h		;bb78   ; marcadorDibujo
	ld bc,00b00h		;bb7b   ; 2.816 bytes
	jp 00059h		;bb7e   ; BIOS LDIRMV - Block transfers to memory from VRAM

; ----------------------------------------------------------------------
; HL, un texto: fila, columna y letras hasta un 0
; ----------------------------------------------------------------------
escribe_texto:
	ld a,(hl)			;bb81
	ld (04102h),a		;bb82   ; a fila del cursor
	inc hl			;bb85
	ld a,(hl)			;bb86
	ld (04103h),a		;bb87   ; a columna del cursor
	inc hl			;bb8a
escribe_texto_letra:
	ld a,(hl)			;bb8b
	inc hl			;bb8c
	or a			;bb8d
	ret z			;bb8e
	call escribe_letra		;bb8f
	jr escribe_texto_letra		;bb92

; ----------------------------------------------------------------------
; DATOS resto_BB94: Dos textos sin uso: 000000 0:00:0 en la fila 20, columna
;   2, y siete bolas y 000 en la 16
;   0xbb94..0xbbb3  (31 bytes)
DATA_resto_BB94:
	defb 014h,002h	; bb94
	defb 030h,030h,030h,030h,030h,030h,020h,030h,03ah,030h,030h,03ah,030h,000h	; bb96  000000 0:00:0.
	defb 014h,010h	; bba4
	defb 02ah,02ah,02ah,02ah,02ah,02ah,02ah,020h,020h,030h,030h,030h,000h	; bba6  *******  000.

; ======================================================================
; CODIGO 0xbbb3..0xbbbf  (12 bytes)
; ======================================================================


prepara_tiempo:
	ld hl,0bbbfh		;bbb3   ; tiempoInicial
	ld de,0bbc7h		;bbb6   ; tiempo
	ld bc,00008h		;bbb9
	ldir		;bbbc
	ret			;bbbe

; ----------------------------------------------------------------------
; DATOS tiempoInicial: 0, 0, 3 y 2: 2:30:0
;   0xbbbf..0xbbc7  (8 bytes)
DATA_tiempoInicial:
	defb 000h,000h,003h,002h,000h,000h,000h,000h	; bbbf  ........

; ----------------------------------------------------------------------
; DATOS tiempo: Decima, segundos, decenas y minutos
;   0xbbc7..0xbbcb  (4 bytes)
DATA_tiempo:
	defb 000h,000h,000h,000h	; bbc7

; ----------------------------------------------------------------------
; DATOS cuentaDecima: Vueltas que faltan para la decima siguiente, de dos en
;   dos
;   0xbbcb..0xbbcc  (1 bytes)
DATA_cuentaDecima:
	defb 000h	; bbcb

; ----------------------------------------------------------------------
; DATOS cuentaBrillo: Lo que falta para que se apague el brillo de cada cifra
;   que ha cambiado
;   0xbbcc..0xbbcf  (3 bytes)
DATA_cuentaBrillo:
	defb 000h,000h,000h	; bbcc

; ======================================================================
; CODIGO 0xbbcf..0xbca0  (209 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; Cuatro vueltas del bucle son una "decima" del marcador
; ----------------------------------------------------------------------
cuenta_tiempo:
	ld a,(0bbcbh)		;bbcf   ; cuentaDecima
	sub 002h		;bbd2   ; de dos en dos: 6, 4, 2, 0
	ld (0bbcbh),a		;bbd4   ; a cuentaDecima
	cp 0feh		;bbd7   ; acaba de pasar por cero
	jr c,pinta_tiempo		;bbd9   ; si cuentaDecima - 2 < 254: a pinta_tiempo
	ld a,006h		;bbdb   ; otras cuatro vueltas
	ld (0bbcbh),a		;bbdd   ; a cuentaDecima
	ld a,(0bbc7h)		;bbe0   ; tiempo
	dec a			;bbe3   ; una decima menos
	ld (0bbc7h),a		;bbe4   ; a tiempo
	cp 0ffh		;bbe7
	jr nz,pinta_tiempo		;bbe9   ; a pinta_tiempo
	ld a,009h		;bbeb   ; de cero a nueve
	ld (0bbc7h),a		;bbed   ; a tiempo
	ld a,007h		;bbf0   ; la cifra que cambia brillaria durante siete vueltas
	ld (0bbcch),a		;bbf2   ; a cuentaBrillo
	ld a,(0bbc8h)		;bbf5
	dec a			;bbf8   ; un segundo menos
	ld (0bbc8h),a		;bbf9
	cp 0ffh		;bbfc   ; pasaba por cero
	jr nz,pinta_tiempo		;bbfe   ; a pinta_tiempo
	ld a,009h		;bc00
	ld (0bbc8h),a		;bc02
	ld a,007h		;bc05
	ld (0bbcdh),a		;bc07
	ld a,(0bbc9h)		;bc0a
	dec a			;bc0d   ; diez segundos menos
	ld (0bbc9h),a		;bc0e
	cp 0ffh		;bc11
	jr nz,pinta_tiempo		;bc13
	ld a,005h		;bc15   ; las decenas de segundo, a cinco
	ld (0bbc9h),a		;bc17
	ld a,007h		;bc1a
	ld (0bbceh),a		;bc1c
	ld a,(0bbcah)		;bc1f
	dec a			;bc22   ; un minuto menos
	ld (0bbcah),a		;bc23
	cp 0ffh		;bc26   ; no quedaban minutos
	jr nz,pinta_tiempo		;bc28
	xor a			;bc2a   ; no queda nada: todo a cero
	ld hl,0bbc7h		;bc2b   ; tiempo
	ld de,0bbc8h		;bc2e
	ld bc,00007h		;bc31
	ld (hl),a			;bc34
	ldir		;bc35
	ld (0bcb0h),a		;bc37   ; y se avisa al bucle
pinta_tiempo:
	ld hl,00613h		;bc3a   ; fila 19, columna 6
	ld (04102h),hl		;bc3d   ; a fila del cursor
	ld de,0bbcah		;bc40   ; minutos
	ld hl,0bbceh		;bc43
	call pinta_cifra_tiempo		;bc46
	ld a,03ah		;bc49   ; dos puntos
	call escribe_letra		;bc4b
	call pinta_cifra_tiempo		;bc4e   ; decenas y segundos
	call pinta_cifra_tiempo		;bc51
	ld a,03ah		;bc54   ; otros dos puntos
	call escribe_letra		;bc56
	ld a,(hl)			;bc59   ; la decima
	add a,a			;bc5a
	ld (0bcb1h),a		;bc5b   ; a brilloLetra
	ld a,(de)			;bc5e
	jp pinta_cifra		;bc5f
pinta_cifra_tiempo:
	ld a,(hl)			;bc62
	add a,a			;bc63
	ld (0bcb1h),a		;bc64   ; a brilloLetra
	ld a,(de)			;bc67
	call pinta_cifra		;bc68
	ld a,(hl)			;bc6b
	or a			;bc6c
	jr z,pinta_cifra_siguiente		;bc6d
	dec a			;bc6f   ; el brillo se va apagando
pinta_cifra_siguiente:
	ld (hl),a			;bc70
	dec hl			;bc71
	dec de			;bc72
	ret			;bc73
pinta_cifra:
	add a,030h		;bc74   ; de numero a letra
	jp escribe_letra		;bc76
pinta_vidas:
	ld hl,01913h		;bc79   ; fila 19, columna 25
	ld (04102h),hl		;bc7c   ; a fila del cursor
	xor a			;bc7f
	ld (0bcb1h),a		;bc80   ; a brilloLetra
	ld a,(0bcb2h)		;bc83   ; vidas
	jp pinta_cifra		;bc86
pinta_puntos:
	ld hl,00611h		;bc89   ; fila 17, columna 6; detras hay dos ceros fijos
	ld (04102h),hl		;bc8c   ; a fila del cursor
	xor a			;bc8f
	ld (0bcb1h),a		;bc90   ; a brilloLetra
	ld hl,0bca0h		;bc93   ; puntos
	ld b,004h		;bc96   ; cuatro cifras
pinta_puntos_cifra:
	ld a,(hl)			;bc98
	inc hl			;bc99
	call pinta_cifra		;bc9a
	djnz pinta_puntos_cifra		;bc9d   ; 4 veces
	ret			;bc9f

; ----------------------------------------------------------------------
; DATOS puntos: Las cuatro cifras del marcador; la ultima, centenas. La cinta
;   trae restos
;   0xbca0..0xbca4  (4 bytes)
DATA_puntos:
	defb 0f9h,0c9h,021h,09eh	; bca0

; ======================================================================
; CODIGO 0xbca4..0xbcb0  (12 bytes)
; ======================================================================


borra_puntos:
	ld hl,0bca0h		;bca4   ; puntos
	xor a			;bca7
	ld (hl),a			;bca8
	inc hl			;bca9
	ld (hl),a			;bcaa
	inc hl			;bcab
	ld (hl),a			;bcac
	inc hl			;bcad
	ld (hl),a			;bcae
	ret			;bcaf

; ----------------------------------------------------------------------
; DATOS quedaTiempo: Cero: se ha acabado
;   0xbcb0..0xbcb1  (1 bytes)
DATA_quedaTiempo:
	defb 000h	; bcb0

; ----------------------------------------------------------------------
; DATOS brilloLetra: El brillo de las cifras que cambian. Se escribe siempre
;   antes de pintar y nadie lo lee: las letras tienen un solo color
;   0xbcb1..0xbcb2  (1 bytes)
DATA_brilloLetra:
	defb 000h	; bcb1

; ----------------------------------------------------------------------
; DATOS vidas: Vidas que quedan, con la que se juega
;   0xbcb2..0xbcb3  (1 bytes)
DATA_vidas:
	defb 000h	; bcb2

; ======================================================================
; CODIGO 0xbcb3..0xbd98  (229 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; L centenas y H millares, con acarreo decimal de cifra en cifra
; ----------------------------------------------------------------------
suma_puntos:
	ld de,0bca3h		;bcb3
	push af			;bcb6
	ld a,(de)			;bcb7
	add a,l			;bcb8   ; suma las centenas
	ld (de),a			;bcb9
	sub 00ah		;bcba   ; pasa de nueve?
	jr c,suma_puntos_millares		;bcbc
	ld (de),a			;bcbe   ; diez menos
suma_puntos_millares:
	ccf			;bcbf   ; el acarreo
	dec de			;bcc0
	ld a,(de)			;bcc1
	adc a,h			;bcc2
	ld (de),a			;bcc3   ; los millares y el acarreo
	sub 00ah		;bcc4
	jr c,suma_puntos_decenas		;bcc6
	ld (de),a			;bcc8
suma_puntos_decenas:
	ccf			;bcc9
	dec de			;bcca
	ld a,(de)			;bccb
	adc a,000h		;bccc   ; solo el acarreo
	ld (de),a			;bcce
	sub 00ah		;bccf
	jr c,suma_puntos_fin		;bcd1
	ld (de),a			;bcd3
suma_puntos_fin:
	ccf			;bcd4
	dec de			;bcd5
	ld a,(de)			;bcd6
	adc a,000h		;bcd7   ; y solo el acarreo: detras no hay mas cifras
	ld (de),a			;bcd9
	call pinta_puntos		;bcda
	pop af			;bcdd
	ret			;bcde

; ----------------------------------------------------------------------
; ===== EL MENU =====
; ----------------------------------------------------------------------
menu:
	call cls		;bcdf
	call pinta_menu		;bce2
menu_mira:
	ld a,001h		;bce5   ; 1: jugar
	call mira_tecla		;bce7   ; la tecla 1
	jp z,menu_a_jugar		;bcea   ; si esta pulsada
	ld a,002h		;bced   ; 2: elegir las teclas
	call mira_tecla		;bcef   ; la tecla 2
	call z,elige_teclas		;bcf2   ; si esta pulsada
	ld a,003h		;bcf5   ; 3: el mando
	call mira_tecla		;bcf7   ; la tecla 3
	call z,elige_mando		;bcfa   ; si esta pulsada
	jr menu_mira		;bcfd
menu_a_jugar:
	call cls		;bcff
	call pinta_marcador		;bd02   ; el marcador, que se queda puesto toda la partida
	ret			;bd05

; ----------------------------------------------------------------------
; Pone la palanca como direcciones y pide las otras cuatro teclas
; ----------------------------------------------------------------------
elige_mando:
	ld hl,0be30h		;bd06   ; teclasMando
	ld de,0be28h		;bd09   ; teclas
	ld bc,00005h		;bd0c   ; cinco bytes, y la palanca son cuatro: el quinto es el 0x21 de la instruccion que va detras, y por un momento es la tecla de golpear
	ldir		;bd0f
	xor a			;bd11
	ld (0bddah),a		;bd12   ; un 0 corta el rotulo de pedir delante de ARRIBA
	ld ix,0be2ch		;bd15   ; desde la quinta
	ld hl,0bdc2h		;bd19   ; textoPulsa
	call escribe_texto		;bd1c   ; textoPulsa
	ld b,004h		;bd1f   ; cuatro teclas
	ld hl,0be02h		;bd21   ; desde GOLPEAR
elige_mando_una:
	push bc			;bd24
	call escribe_texto		;bd25
	push hl			;bd28
	ld a,014h		;bd29   ; una pausa contra los rebotes
	call pausa_veces		;bd2b
elige_mando_espera:
	call espera_una_tecla		;bd2e
	cp (ix-001h)		;bd31   ; que no sea la que se acaba de dar
	jr z,elige_mando_espera		;bd34
	ld (ix+000h),a		;bd36
	inc ix		;bd39
	ld a,006h		;bd3b   ; el sonido de la bomba
	call toca_sonido		;bd3d
	ld a,028h		;bd40   ; 40 veces 27 milisegundos
	call pausa_veces		;bd42
	pop hl			;bd45
	pop bc			;bd46
	djnz elige_mando_una		;bd47
	ld a,041h		;bd49   ; repone la A de ARRIBA
	ld (0bddah),a		;bd4b
	ld hl,0bd98h		;bd4e   ; y borra la linea
	jp escribe_texto		;bd51   ; textoBorra
elige_teclas:
	ld b,008h		;bd54   ; las ocho
	ld ix,0be28h		;bd56   ; teclas
	ld hl,0bdc2h		;bd5a   ; textoPulsa
elige_teclas_una:
	push bc			;bd5d
	call escribe_texto		;bd5e
	push hl			;bd61
	ld a,014h		;bd62   ; 20 veces 27 milisegundos
	call pausa_veces		;bd64
elige_teclas_espera:
	call espera_una_tecla		;bd67
	cp (ix-001h)		;bd6a   ; que no sea la que se acaba de dar
	jr z,elige_teclas_espera		;bd6d
	ld (ix+000h),a		;bd6f
	inc ix		;bd72
	ld a,006h		;bd74   ; el sonido de la bomba
	call toca_sonido		;bd76
	ld a,028h		;bd79   ; 40 veces 27 milisegundos
	call pausa_veces		;bd7b
	pop hl			;bd7e
	pop bc			;bd7f
	djnz elige_teclas_una		;bd80
	ld hl,0bd98h		;bd82   ; textoBorra
	jp escribe_texto		;bd85   ; textoBorra
espera_una_tecla:
	ld a,04fh		;bd88   ; 80 teclas: diez filas de ocho, con la palanca y el boton del mando
espera_una_tecla_mira:
	push af			;bd8a
	call mira_tecla		;bd8b
	pop de			;bd8e
	ld a,d			;bd8f
	ret z			;bd90   ; pulsada: vuelve con su numero
	dec a			;bd91
	cp 0ffh		;bd92   ; las 80 miradas: otra vez
	jr nz,espera_una_tecla_mira		;bd94
	jr espera_una_tecla		;bd96

; ----------------------------------------------------------------------
; DATOS textoBorra: Una linea de espacios en la fila 13
;   0xbd98..0xbdc2  (42 bytes)
DATA_textoBorra:
	defb 00dh,000h	; bd98
	defb 020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,020h,000h	; bd9a                                         .

; ----------------------------------------------------------------------
; DATOS textoPulsa: PULSA UNA TECLA PARA: ARRIBA. Con el mando se le pone un 0
;   delante de ARRIBA (0xBDDA)
;   0xbdc2..0xbde1  (31 bytes)
DATA_textoPulsa:
	defb 00dh,001h	; bdc2
	defb 050h,055h,04ch,053h,041h,020h,055h,04eh,041h,020h,054h,045h,043h,04ch,041h,020h,050h,041h,052h,041h,03ah,020h,041h,052h,052h,049h,042h,041h,000h	; bdc4  PULSA UNA TECLA PARA: ARRIBA.

; ----------------------------------------------------------------------
; DATOS textosTeclas: ABAJO, IZQUIERDA, DERECHA, GOLPEAR, PATADA, PAUSA y
;   RESET, en la fila 13, columna 23. Detras, un byte suelto
;   0xbde1..0xbe28  (71 bytes)
DATA_textosTeclas:
	defb 00dh,017h	; bde1
	defb 041h,042h,041h,04ah,04fh,020h,000h	; bde3
	defb 00dh,017h	; bdea
	defb 049h,05ah,051h,055h,049h,045h,052h,044h,041h,000h	; bdec  IZQUIERDA.
	defb 00dh,017h	; bdf6
	defb 044h,045h,052h,045h,043h,048h,041h,020h,020h,000h	; bdf8  DERECHA  .
	defb 00dh,017h	; be02
	defb 047h,04fh,04ch,050h,045h,041h,052h,000h	; be04  GOLPEAR.
	defb 00dh,017h	; be0c
	defb 050h,041h,054h,041h,044h,041h,020h,000h	; be0e  PATADA .
	defb 00dh,017h	; be16
	defb 050h,041h,055h,053h,041h,020h,000h	; be18
	defb 00dh,017h	; be1f
	defb 052h,045h,053h,045h,054h,000h	; be21
	defb 002h	; be27

; ----------------------------------------------------------------------
; DATOS teclas: Las ocho teclas (fila x 8 + bit): Q, A, O, P, espacio, GRAPH,
;   H y ESC
;   0xbe28..0xbe30  (8 bytes)
DATA_teclas:
	defb 026h,016h,024h,025h,040h,032h,01dh,03ah	; be28  &.$%@2.:

; ----------------------------------------------------------------------
; DATOS teclasMando: Las cuatro direcciones de la palanca, en la decima fila
;   del teclado
;   0xbe30..0xbe34  (4 bytes)
DATA_teclasMando:
	defb 04dh,04eh,04ch,04fh	; be30

; ======================================================================
; CODIGO 0xbe34..0xbe45  (17 bytes)
; ======================================================================


pinta_menu:
	ld hl,0be67h		;be34   ; textosMenu
	xor a			;be37
	ld (0bcb1h),a		;be38   ; a brilloLetra
	ld b,007h		;be3b   ; siete textos de los ocho que hay: el de DINAMIC 1989 se queda sin pintar
pinta_menu_texto:
	push bc			;be3d
	call escribe_texto		;be3e
	pop bc			;be41
	djnz pinta_menu_texto		;be42
	ret			;be44

; ----------------------------------------------------------------------
; DATOS textoGameOver: GAME  OVER, fila 5, columna 11
;   0xbe45..0xbe52  (13 bytes)
DATA_textoGameOver:
	defb 005h,00bh	; be45
	defb 047h,041h,04dh,045h,020h,020h,04fh,056h,045h,052h,000h	; be47  GAME  OVER.

; ----------------------------------------------------------------------
; DATOS textoTiempo: SE ACABO EL TIEMPO, fila 5, columna 8
;   0xbe52..0xbe67  (21 bytes)
DATA_textoTiempo:
	defb 005h,008h	; be52
	defb 053h,045h,020h,041h,043h,041h,042h,04fh,020h,045h,04ch,020h,054h,049h,045h,04dh,050h,04fh,000h	; be54  SE ACABO EL TIEMPO.

; ----------------------------------------------------------------------
; DATOS textosMenu: El titulo, las tres opciones, los tres nombres y DINAMIC
;   1989
;   0xbe67..0xbef8  (145 bytes)
DATA_textosMenu:
	defb 002h,00ah	; be67
	defb 041h,046h,054h,045h,052h,020h,054h,048h,045h,020h,057h,041h,052h,000h	; be69  AFTER THE WAR.
	defb 006h,00bh	; be77
	defb 031h,020h,020h,04ah,055h,047h,041h,052h,000h	; be79  1  JUGAR.
	defb 008h,00bh	; be82
	defb 032h,020h,020h,054h,045h,043h,04ch,041h,044h,04fh,000h	; be84  2  TECLADO.
	defb 00ah,00bh	; be8f
	defb 033h,020h,020h,04ah,04fh,059h,053h,054h,049h,043h,04bh,000h	; be91  3  JOYSTICK.
	defb 012h,003h	; be9d
	defb 050h,052h,04fh,047h,052h,041h,04dh,041h,03ah,020h,045h,04eh,052h,049h,051h,055h,045h,020h,043h,045h,052h,056h,045h,052h	; be9f  PROGRAMA: ENRIQUE CERVER
	defb 041h,000h	; beb7
	defb 014h,003h,056h,045h,052h,053h,049h,04fh,04eh,020h,04dh,053h,058h,03ah,04dh,041h,052h,043h,04fh,053h,020h,04ah,04fh,055h,052h	; beb9  ..VERSION MSX:MARCOS JOUR
	defb 04fh,04eh	; bed2
	defb 000h,016h,007h,047h,052h,041h,046h,049h,043h,04fh,053h,03ah,020h,053h,04eh,041h,054h,043h	; bed4  ...GRAFICOS: SNATC
	defb 048h,04fh	; bee6
	defb 000h,018h,00ah,044h,049h,04eh,041h,04dh,049h,043h,020h,031h,039h	; bee8  ...DINAMIC 19
	defb 038h,039h,000h	; bef5

; ======================================================================
; CODIGO 0xbef8..0xbf60  (104 bytes)
; ======================================================================


escribe_letra:
	push af			;bef8
	push bc			;bef9
	push de			;befa
	push hl			;befb
	call pinta_letra		;befc
	pop hl			;beff
	pop de			;bf00
	pop bc			;bf01
	pop af			;bf02
	ret			;bf03

; ----------------------------------------------------------------------
; ===== LOS ENEMIGOS =====
; Hay sitio para tres a la vez, en fichas de 16 bytes (0xBF62): tipo, cuatro datos de la lista, columna del recorrido, altura, accion, guion,
; figura, columna en la ventana y reloj. La lista de cada fase (0xBF9A) dice en que columna entra cada uno.
; ----------------------------------------------------------------------
enemigos:
	ld hl,(0bf60h)		;bf04   ; el siguiente de la lista
	ld e,(hl)			;bf07
	inc hl			;bf08
	ld d,(hl)			;bf09
	inc hl			;bf0a
	push hl			;bf0b
	ld hl,(0d0b7h)		;bf0c   ; columnaRecorrido
	call compara_hl_de		;bf0f   ; le toca en esta columna?
	pop hl			;bf12
	jr nz,mueve_enemigos		;bf13
	push hl			;bf15   ; busca una ficha libre
	ld hl,0bf62h		;bf16   ; fichas
	ld de,00010h		;bf19
	ld b,003h		;bf1c   ; tres
enemigos_libre:
	ld a,(hl)			;bf1e
	or a			;bf1f
	jr z,enemigo_nuevo		;bf20
	add hl,de			;bf22
	djnz enemigos_libre		;bf23   ; 3 veces
	pop hl			;bf25   ; no la hay: este enemigo no sale, y se pasa al siguiente
	ld de,00005h		;bf26
	add hl,de			;bf29   ; salta sus cinco datos
	ld (0bf60h),hl		;bf2a   ; a pSalidas
	jr enemigos		;bf2d   ; a enemigos
enemigo_nuevo:
	pop de			;bf2f
	ex de,hl			;bf30
	ld bc,00005h		;bf31
	ldir		;bf34   ; copia sus cinco bytes
	ld (0bf60h),hl		;bf36   ; a pSalidas
	jr enemigos		;bf39   ; y puede que en la misma columna entre otro
mueve_enemigos:
	ld hl,0bf62h		;bf3b   ; fichas
	ld de,00010h		;bf3e
	ld b,003h		;bf41
mueve_enemigo:
	push bc			;bf43
	push de			;bf44
	push hl			;bf45
	ld a,(hl)			;bf46
	or a			;bf47   ; ficha libre
	jr z,enemigo_siguiente		;bf48
	res 7,a		;bf4a   ; quita el bit de puesto en marcha
	dec a			;bf4c
	add a,a			;bf4d   ; dos bytes por tipo
	ld hl,0bf92h		;bf4e   ; rutinasEnemigos
	call suma_a_hl		;bf51   ; el dato que toca de rutinasEnemigos
	ld a,(hl)			;bf54   ; HL = la palabra que hay ahi
	inc hl			;bf55
	ld h,(hl)			;bf56
	ld l,a			;bf57   ; a la rutina de su tipo, que acaba en 0xBF59
	jp (hl)			;bf58
enemigo_siguiente:
	pop hl			;bf59
enemigo_siguiente_2:
	pop de			;bf5a
	pop bc			;bf5b
	add hl,de			;bf5c
	djnz mueve_enemigo		;bf5d
	ret			;bf5f

; ----------------------------------------------------------------------
; DATOS pSalidas: El siguiente enemigo de la lista
;   0xbf60..0xbf62  (2 bytes)
DATA_pSalidas:
	defb 000h,000h	; bf60

; ----------------------------------------------------------------------
; DATOS fichas: Las tres fichas de enemigos. En la cinta trae restos de codigo
;   0xbf62..0xbf92  (48 bytes)
DATA_fichas:
	defb 000h,000h,000h,0c9h,000h,000h,0ddh,07eh,000h,0cdh,084h,0bfh,07ah,087h,087h,054h	; bf62  .......~....z..T
	defb 05dh,0cbh,05ah,020h,008h,0cbh,03fh,0cbh,013h,0cbh,012h,018h,0f4h,0cdh,090h,0bfh	; bf72  ].Z ..?.........
	defb 018h,0d5h,021h,0b1h,0c1h,0cdh,08fh,0bfh,07eh,023h,066h,06fh,0c9h,087h,0e9h,0c3h	; bf82  ..!.....~#fo....

; ----------------------------------------------------------------------
; DATOS rutinasEnemigos: Una rutina por tipo: 1, el luchador; 2, el pistolero;
;   3, el gigante; 4, la bomba
;   0xbf92..0xbf9a  (8 bytes)
DATA_rutinasEnemigos:
	defw 0c3ebh,0c304h,0c13eh,0c280h	; bf92  -> luchador pistolero gigante bomba

; ----------------------------------------------------------------------
; DATOS salidasFase1: Los enemigos de la fase 1: columna, tipo y cuatro datos
;   (donde entra, altura o velocidad, habilidad y golpes que aguanta)
;   0xbf9a..0xc011  (119 bytes)
DATA_salidasFase1:
	defb 046h,000h,001h,000h,000h,050h,001h	; bf9a
	defb 052h,000h,001h,000h,000h,050h,001h	; bfa1
	defb 062h,000h,001h,000h,000h,050h,001h	; bfa8
	defb 078h,000h,001h,000h,000h,054h,001h	; bfaf
	defb 07ch,000h,004h,0d0h,018h,001h,0fdh	; bfb6
	defb 082h,000h,004h,0ech,018h,000h,000h	; bfbd
	defb 08ch,000h,001h,000h,000h,054h,001h	; bfc4
	defb 09ch,000h,001h,000h,000h,054h,002h	; bfcb
	defb 0b8h,000h,001h,000h,000h,056h,002h	; bfd2
	defb 0d2h,000h,004h,0cah,028h,002h,000h	; bfd9
	defb 0d2h,000h,004h,0e8h,030h,0ffh,0fch	; bfe0
	defb 0dch,000h,001h,000h,000h,056h,002h	; bfe7
	defb 000h,001h,001h,000h,000h,056h,002h	; bfee
	defb 004h,001h,004h,0f2h,040h,0ffh,0fch	; bff5
	defb 010h,001h,001h,000h,000h,056h,002h	; bffc
	defb 026h,001h,001h,000h,000h,056h,002h	; c003
	defb 040h,001h,003h,0ffh,000h,050h,02ch	; c00a

; ----------------------------------------------------------------------
; DATOS salidasFase2: Los de la fase 2
;   0xc011..0xc0a4  (147 bytes)
DATA_salidasFase2:
	defb 081h,001h,004h,0c7h,018h,001h,0feh	; c011
	defb 081h,001h,004h,0d3h,018h,001h,000h	; c018
	defb 082h,001h,001h,000h,000h,062h,002h	; c01f
	defb 086h,001h,004h,0f8h,03ch,0feh,0fch	; c026
	defb 09ah,001h,002h,0bch,000h,000h,001h	; c02d
	defb 0a4h,001h,001h,000h,000h,062h,002h	; c034
	defb 0c2h,001h,001h,000h,000h,062h,002h	; c03b
	defb 0d1h,001h,002h,0bch,000h,000h,002h	; c042
	defb 0f4h,001h,001h,000h,000h,06eh,003h	; c049
	defb 004h,002h,002h,0bch,000h,001h,003h	; c050
	defb 008h,002h,001h,000h,000h,06eh,003h	; c057
	defb 01ch,002h,004h,0ceh,03ch,002h,000h	; c05e
	defb 02ah,002h,001h,000h,000h,073h,003h	; c065
	defb 02eh,002h,004h,0fah,018h,0feh,0feh	; c06c
	defb 030h,002h,002h,0bch,000h,001h,003h	; c073
	defb 03ah,002h,001h,000h,000h,087h,003h	; c07a
	defb 058h,002h,001h,000h,000h,087h,003h	; c081
	defb 05ch,002h,002h,0bch,000h,001h,003h	; c088
	defb 062h,002h,004h,0ech,03ch,000h,000h	; c08f
	defb 066h,002h,001h,000h,000h,087h,003h	; c096
	defb 080h,002h,003h,0ffh,000h,06eh,035h	; c09d

; ----------------------------------------------------------------------
; DATOS salidasFase3: Los de la fase 3
;   0xc0a4..0xc13e  (154 bytes)
DATA_salidasFase3:
	defb 0c4h,002h,001h,000h,000h,0a0h,004h	; c0a4
	defb 0c8h,002h,004h,0efh,040h,0ffh,0fch	; c0ab
	defb 0e4h,002h,004h,0f6h,018h,0ffh,0feh	; c0b2
	defb 0e4h,002h,004h,0feh,040h,0feh,0fch	; c0b9
	defb 0eeh,002h,001h,000h,000h,0b9h,004h	; c0c0
	defb 0f3h,002h,002h,0bch,000h,001h,003h	; c0c7
	defb 0f8h,002h,001h,000h,000h,0a0h,004h	; c0ce
	defb 020h,003h,001h,000h,000h,0b9h,004h	; c0d5
	defb 024h,003h,002h,0bch,000h,001h,003h	; c0dc
	defb 028h,003h,001h,000h,000h,096h,004h	; c0e3
	defb 03eh,003h,004h,0dah,028h,000h,000h	; c0ea
	defb 03eh,003h,004h,0eah,028h,000h,000h	; c0f1
	defb 048h,003h,001h,000h,000h,0afh,004h	; c0f8
	defb 05ch,003h,001h,000h,000h,0b9h,004h	; c0ff
	defb 066h,003h,002h,0bch,000h,001h,004h	; c106
	defb 068h,003h,004h,0e0h,040h,000h,0fch	; c10d
	defb 074h,003h,001h,000h,000h,0b9h,004h	; c114
	defb 080h,003h,004h,0e8h,040h,000h,0fdh	; c11b
	defb 08eh,003h,001h,000h,000h,0b4h,004h	; c122
	defb 0a2h,003h,001h,000h,000h,0e6h,004h	; c129
	defb 0a2h,003h,002h,0bch,000h,001h,004h	; c130
	defb 0c0h,003h,003h,0ffh,000h,0aah,035h	; c137

; ======================================================================
; CODIGO 0xc13e..0xc151  (19 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ----- El gigante del final de cada fase. Mientras vive, el decorado no corre -----
; ----------------------------------------------------------------------
gigante:
	pop hl			;c13e
	push hl			;c13f
	bit 7,(hl)		;c140
	jr nz,$+16		;c142
	ld bc,00010h		;c144
	call pon_en_marcha		;c147
	ld a,001h		;c14a   ; para el decorado
	ld (0c80eh),a		;c14c   ; a decoradoParado
	jr gigante		;c14f

; ----------------------------------------------------------------------
; DATOS giganteRetrocede: Con 1, anda hacia atras hasta apartarse
;   0xc151..0xc152  (1 bytes)
DATA_giganteRetrocede:
	defb 000h	; c151

; ======================================================================
; CODIGO 0xc152..0xc303  (433 bytes)
; ======================================================================


gigante_piensa:
	push hl			;c152
	pop ix		;c153
	call distancia		;c155
	cp 005h		;c158   ; a menos de cinco columnas, empuja al protagonista
	jr nc,gigante_elige		;c15a   ; si lo que los separa >= 5
	ld de,00005h		;c15c
	and a			;c15f   ; sin acarreo, para restar
	sbc hl,de		;c160
	ld (0ba95h),hl		;c162   ; a columnaProta
gigante_elige:
	ld a,(ix+008h)		;c165   ; su accion
	or a			;c168
	jp nz,gigante_sigue		;c169   ; sigue con lo que hacia
	ld a,(ix+00ch)		;c16c   ; su columna en la ventana
	cp 024h		;c16f   ; ya esta lejos: deja de retroceder
	jr c,gigante_cerca		;c171   ; si su columna en la ventana < 36
	xor a			;c173
	ld (0c151h),a		;c174   ; a giganteRetrocede
gigante_cerca:
	ld a,(ix+00ch)		;c177   ; su columna en la ventana
	cp 010h		;c17a
	jr nc,gigante_retrocede		;c17c   ; si su columna en la ventana >= 16
	ld a,r		;c17e   ; una de cada cuatro veces, si esta pegado a la izquierda
	rrca			;c180
	and 003h		;c181   ; 0, 1, 2 o 3
	jr nz,gigante_retrocede		;c183   ; si un numero al azar (de 0 a 3) no es 0
	inc a			;c185
	ld (0c151h),a		;c186   ; a giganteRetrocede
gigante_retrocede:
	ld a,(0c151h)		;c189   ; giganteRetrocede
	or a			;c18c
	jr z,gigante_distancia		;c18d   ; si giganteRetrocede es 0
	ld a,002h		;c18f   ; hacia atras
	jp gigante_empieza		;c191
gigante_distancia:
	ld a,(ix+00ch)		;c194   ; su columna en la ventana
	cp 030h		;c197   ; lejos por la derecha, se acerca
	ld a,001h		;c199
	jp nc,gigante_empieza		;c19b   ; si su columna en la ventana >= 48
	call distancia		;c19e   ; lo que hay entre los dos
	cp 007h		;c1a1   ; a menos de siete, el golpe corto (11)
	jr c,gigante_golpe_corto		;c1a3   ; si lo que los separa < 7: a gigante_golpe_corto
	cp 00ah		;c1a5   ; de siete a nueve, intenta sujetarlo
	jp c,gigante_sujeta		;c1a7   ; si lo que los separa < 10
gigante_distancia_2:
	cp 00dh		;c1aa   ; de 10 a 12
	jr c,gigante_corta		;c1ac   ; a gigante_corta
	cp 011h		;c1ae   ; de 13 a 16
	jr c,gigante_media		;c1b0
	cp 015h		;c1b2   ; de 17 a 20
	jp c,gigante_salta		;c1b4
	jr gigante_lejos		;c1b7   ; a gigante_lejos
gigante_media:
	ld a,(ix+003h)		;c1b9   ; habilidad
	cp 05ah		;c1bc   ; con menos de 90 de habilidad, el de la fase 1, no se protege
	jr c,gigante_media_2		;c1be   ; si habilidad < 90
	ld a,(0ba9dh)		;c1c0   ; accion
	cp 00dh		;c1c3   ; de la patada en el aire
	jr nz,gigante_media_2		;c1c5   ; si accion no es 13
	ld e,008h		;c1c7   ; se cubre (8)
	call con_habilidad		;c1c9
	jr c,gigante_empieza		;c1cc   ; si el azar es menor que su habilidad: a gigante_empieza
gigante_media_2:
	ld a,(ix+00ch)		;c1ce   ; su columna en la ventana
	cp 00ah		;c1d1   ; en el borde, se queda quieto (12)
	ld a,00ch		;c1d3
	jr c,gigante_empieza		;c1d5   ; si su columna en la ventana < 10: a gigante_empieza
	ld a,r		;c1d7   ; el reloj de refresco del Z80 hace de azar
	rrca			;c1d9
	and 001h		;c1da
	inc a			;c1dc   ; anda, hacia delante o hacia atras
	ld e,a			;c1dd
	call con_habilidad		;c1de
	jr c,gigante_empieza		;c1e1   ; si el azar es menor que su habilidad: a gigante_empieza
	ld a,00ch		;c1e3
	jr gigante_empieza		;c1e5   ; a gigante_empieza
gigante_lejos:
	ld a,r		;c1e7
	rrca			;c1e9
	and 00fh		;c1ea   ; de 0 a 15
	cp 00dh		;c1ec   ; 13 de cada 16 veces avanza
	ld a,002h		;c1ee
	jr nc,gigante_empieza		;c1f0   ; si un numero al azar (de 0 a 15) >= 13: a gigante_empieza
	dec a			;c1f2
	jr gigante_empieza		;c1f3   ; a gigante_empieza
gigante_corta:
	ld a,(0ba9dh)		;c1f5   ; accion
	cp 00dh		;c1f8   ; ante la patada en el aire, se cubre
	ld e,008h		;c1fa
	jr nz,gigante_corta_2		;c1fc   ; si accion no es 13
	call con_habilidad		;c1fe
	jr c,gigante_empieza		;c201   ; si el azar es menor que su habilidad
gigante_corta_2:
	call con_habilidad		;c203
	jr c,gigante_punio		;c206   ; si el azar es menor que su habilidad
	ld a,r		;c208
	rrca			;c20a
	and 001h		;c20b
	inc a			;c20d   ; anda
	jr gigante_empieza		;c20e
gigante_punio:
	call con_habilidad		;c210
	ld a,004h		;c213   ; un punietazo (4) o dos (5)
	jr nc,gigante_empieza		;c215   ; si el azar no baja de su habilidad
	inc a			;c217
	jr gigante_empieza		;c218
gigante_golpe_corto:
	ld a,00bh		;c21a
gigante_empieza:
	ld (ix+008h),a		;c21c   ; a su accion
	ld hl,0c8fdh		;c21f   ; el guion de la accion
	call busca_guion		;c222   ; guionesGigante
	ld (ix+009h),l		;c225   ; a su guion
	ld (ix+00ah),h		;c228   ; a su guion, el byte alto
gigante_sigue:
	ld a,002h		;c22b   ; sus golpes son de la clase 2, y su muerte, la accion 10
	ld b,00ah		;c22d
	ld c,02ch		;c22f   ; sus figuras empiezan en la 44
	jp sigue_guion		;c231
gigante_sujeta:
	ld a,(ix+003h)		;c234   ; hace falta una habilidad de 70: los tres la tienen
	cp 046h		;c237
	jp c,gigante_distancia_2		;c239   ; si habilidad < 70
	ld a,020h		;c23c   ; pone al protagonista en el suelo
	ld (0ba99h),a		;c23e   ; a alturaProta
	xor a			;c241   ; sin accion propia
	ld (0ba9dh),a		;c242   ; a accion
	ld a,012h		;c245   ; y lo obliga a la de sujetado
	ld (0c80dh),a		;c247   ; a accionForzada
	ld l,(ix+005h)		;c24a   ; su columna
	ld h,(ix+006h)		;c24d   ; su columna, el byte alto
	ld de,00009h		;c250   ; nueve columnas por delante
	and a			;c253   ; sin acarreo, para restar
	sbc hl,de		;c254
	ld (0ba95h),hl		;c256   ; a columnaProta
	ld a,003h		;c259   ; tres series de punietazos
	jr gigante_empieza		;c25b   ; a gigante_empieza
gigante_salta:
	ld a,(ix+003h)		;c25d   ; habilidad
	cp 046h		;c260
	jp c,gigante_media		;c262   ; si habilidad < 70
	call con_habilidad		;c265   ; con el azar en contra, avanza
	ld a,001h		;c268
	jp nc,gigante_empieza		;c26a   ; si el azar no baja de su habilidad
	ld a,(ix+003h)		;c26d   ; los de las fases 1 y 2 no llegan a 140
	cp 08ch		;c270
	ld a,00dh		;c272   ; salta hacia delante y sigue andando (13)
	jr c,gigante_empieza		;c274   ; si habilidad < 140: a gigante_empieza
	call con_habilidad		;c276
	ld a,007h		;c279   ; salta y golpea (7)
	jr c,gigante_empieza		;c27b   ; si el azar es menor que su habilidad: a gigante_empieza
	dec a			;c27d   ; o solo salta (6)
	jr gigante_empieza		;c27e   ; a gigante_empieza

; ----------------------------------------------------------------------
; ----- La bomba: sale por el aire, cae, parpadea y estalla -----
; ----------------------------------------------------------------------
bomba:
	pop hl			;c280
	push hl			;c281
	bit 7,(hl)		;c282
	jr nz,bomba_vuela		;c284
	ld b,000h		;c286   ; la figura del principio
	inc hl			;c288   ; la altura a la que sale
	inc hl			;c289
	ld c,(hl)			;c28a   ; sube o cae desde la linea que dice su ficha
	dec hl			;c28b
	dec hl			;c28c
	call pon_en_marcha		;c28d
	jr bomba		;c290
bomba_vuela:
	push hl			;c292
	pop ix		;c293
	ld a,(ix+00bh)		;c295   ; con la figura 4 (la 0x3A) suena
	cp 004h		;c298
	ld a,006h		;c29a
	call z,toca_sonido		;c29c   ; si su figura es 4
	ld a,(ix+008h)		;c29f   ; su accion
	or a			;c2a2
	jr nz,bomba_mira_suelo		;c2a3   ; si su accion no es 0
	ld a,(ix+00bh)		;c2a5   ; su figura
	or a			;c2a8   ; la primera vez, la accion en la que viene de lejos y va creciendo; despues, la otra
	ld a,002h		;c2a9
	jr nz,bomba_guion		;c2ab   ; si su figura no es 0
	dec a			;c2ad
bomba_guion:
	ld (ix+008h),a		;c2ae   ; a su accion
	ld hl,0ca22h		;c2b1   ; guionesBomba
	call busca_guion		;c2b4   ; guionesBomba
	ld (ix+009h),l		;c2b7   ; a su guion
	ld (ix+00ah),h		;c2ba   ; a su guion, el byte alto
bomba_mira_suelo:
	ld a,(ix+008h)		;c2bd   ; su accion
	cp 003h		;c2c0
	jr z,bomba_mueve		;c2c2   ; si su accion es 3
	bit 7,(ix+004h)		;c2c4   ; sube todavia
	jr nz,bomba_mueve		;c2c8   ; si el bit 7 de golpes que aguanta es 1
	ld a,(ix+007h)		;c2ca   ; su altura
	cp 058h		;c2cd   ; ha llegado al suelo
	jr c,bomba_mueve		;c2cf   ; si su altura < 88
	ld a,003h		;c2d1   ; a parpadear y estallar
	jr bomba_guion		;c2d3
bomba_mueve:
	ld a,(ix+008h)		;c2d5   ; su accion
	cp 003h		;c2d8   ; en el suelo no se mueve
	jr z,bomba_sigue		;c2da   ; si su accion es 3
	ld l,(ix+005h)		;c2dc   ; avanza lo que diga su ficha
	ld h,(ix+006h)		;c2df   ; su columna, el byte alto
	ld a,(ix+003h)		;c2e2   ; habilidad
	call suma_signo		;c2e5
	ld (ix+005h),l		;c2e8   ; a su columna
	ld (ix+006h),h		;c2eb   ; a su columna, el byte alto
	ld a,(ix+004h)		;c2ee   ; y sube o baja
	add a,(ix+007h)		;c2f1   ; su altura
	ld (ix+007h),a		;c2f4   ; a su altura
	inc (ix+004h)		;c2f7   ; cada vuelta, una linea mas deprisa
bomba_sigue:
	ld a,004h		;c2fa   ; sus golpes son de la clase 4: matan
	ld b,003h		;c2fc
	ld c,036h		;c2fe   ; sus figuras empiezan en la 54
	jp sigue_guion		;c300

; ----------------------------------------------------------------------
; DATOS esperaTiro: Vueltas que faltan para el siguiente disparo
;   0xc303..0xc304  (1 bytes)
DATA_esperaTiro:
	defb 000h	; c303

; ======================================================================
; CODIGO 0xc304..0xc3e7  (227 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ----- El pistolero: llega por la izquierda, por detras. Sin pistola, agarra al protagonista -----
; ----------------------------------------------------------------------
pistolero:
	pop hl			;c304
	push hl			;c305
	bit 7,(hl)		;c306
	jr nz,pistolero_piensa		;c308
	ld a,001h		;c30a   ; el primer tiro, a la vuelta siguiente
	ld (0c303h),a		;c30c   ; a esperaTiro
	ld bc,00020h		;c30f
	call pon_en_marcha		;c312
	jr pistolero		;c315
pistolero_piensa:
	push hl			;c317
	pop ix		;c318
	call distancia		;c31a
	cp 0fah		;c31d   ; si ya lo ha alcanzado
	jr c,pistolero_elige		;c31f   ; si lo que los separa < 250
	res 0,(ix+003h)		;c321   ; deja la pistola
pistolero_elige:
	ld a,(ix+008h)		;c325   ; su accion
	or a			;c328
	jp nz,pistolero_sigue		;c329   ; si su accion no es 0
	ld a,(0ba9dh)		;c32c   ; con el protagonista cayendo, sigue andando
	cp 013h		;c32f
	jr nz,pistolero_armado		;c331   ; si accion no es 19
pistolero_anda:
	ld a,(ix+003h)		;c333   ; 1, sin pistola; 2, con ella
	inc a			;c336
pistolero_empieza:
	ld (ix+008h),a		;c337   ; a su accion
	ld hl,0ca72h		;c33a   ; guionesPistolero
	call busca_guion		;c33d   ; guionesPistolero
	ld (ix+009h),l		;c340   ; a su guion
	ld (ix+00ah),h		;c343   ; a su guion, el byte alto
	jp pistolero_sigue		;c346
pistolero_armado:
	bit 0,(ix+003h)		;c349   ; bit 0: tiene la pistola
	jr z,pistolero_sin_pistola		;c34d   ; si el bit 0 de habilidad es 0: a pistolero_sin_pistola
	ld a,(0cad7h)		;c34f   ; solo hay una bala a la vez
	or a			;c352
	jr nz,pistolero_apunta		;c353   ; si balaPaso no es 0: a pistolero_apunta
	ld a,(0c303h)		;c355   ; cuenta para el siguiente tiro
	dec a			;c358
	ld (0c303h),a		;c359   ; a esperaTiro
	jr nz,pistolero_apunta		;c35c   ; si esperaTiro - 1 no es 0
	ld a,r		;c35e
	and 007h		;c360
	inc a			;c362   ; de una a ocho vueltas
	ld (0c303h),a		;c363   ; a esperaTiro
	ld a,(ix+00ch)		;c366   ; su columna en la ventana
	cp 020h		;c369   ; solo dispara desde la mitad izquierda de la ventana
	jr nc,pistolero_apunta		;c36b   ; si su columna en la ventana >= 32
	ld a,001h		;c36d   ; la bala
	ld (0cad7h),a		;c36f   ; a balaPaso
	ld a,(ix+00ch)		;c372   ; su columna en la ventana
	add a,00dh		;c375   ; sale 13 columnas por delante, a la altura del pecho
	ld l,a			;c377
	ld h,026h		;c378   ; linea 38
	ld (0cad8h),hl		;c37a   ; a balaSitio
	ld a,001h		;c37d   ; el tiro
	call toca_sonido		;c37f
pistolero_apunta:
	ld hl,(0d0b7h)		;c382   ; columnaRecorrido
	ld e,(ix+005h)		;c385   ; su columna
	ld d,(ix+006h)		;c388   ; su columna, el byte alto
	and a			;c38b   ; sin acarreo, para restar
	sbc hl,de		;c38c
	ld a,l			;c38e
	cp 038h		;c38f   ; se acerca hasta la columna 9 de la ventana
	jr nc,pistolero_anda		;c391   ; a pistolero_anda
	ld a,003h		;c393   ; y ahi se para y apunta
	jr pistolero_empieza		;c395   ; a pistolero_empieza
pistolero_sin_pistola:
	call distancia		;c397
	neg		;c39a   ; al reves
	add a,006h		;c39c
	cp 00ch		;c39e   ; a seis columnas o menos
	jr nc,pistolero_anda		;c3a0   ; si -(lo que los separa) + 6 >= 12: a pistolero_anda
	ld hl,(0ba95h)		;c3a2   ; se le pega por la espalda
	dec hl			;c3a5   ; cuatro columnas por detras
	dec hl			;c3a6
	dec hl			;c3a7
	dec hl			;c3a8
	ld (ix+005h),l		;c3a9   ; a su columna
	ld (ix+006h),h		;c3ac   ; a su columna, el byte alto
	ld a,011h		;c3af   ; lo sujeta: accion 17
	ld (0c80dh),a		;c3b1   ; a accionForzada
	ld a,004h		;c3b4   ; y lo golpea
	jp pistolero_empieza		;c3b6
pistolero_sigue:
	ld a,001h		;c3b9   ; sus golpes son de la clase 1, y su muerte, la accion 6
	ld b,006h		;c3bb
	ld c,01eh		;c3bd   ; sus figuras empiezan en la 30
	jp sigue_guion		;c3bf

; ----------------------------------------------------------------------
; La pistola que se le cae al recibir un golpe
; ----------------------------------------------------------------------
pistola_vuela:
	ld a,(0c3e7h)		;c3c2   ; hayPistola
	or a			;c3c5
	ret z			;c3c6   ; si hayPistola es 0
	ld hl,(0c3e9h)		;c3c7   ; pistolaSitio
	dec l			;c3ca   ; una columna a la izquierda
	ld a,(0c3e8h)		;c3cb   ; pistolaVelocidad
	push af			;c3ce
	add a,h			;c3cf   ; y cada vez cae mas deprisa
	ld h,a			;c3d0
	ld (0c3e9h),hl		;c3d1   ; a pistolaSitio
	pop af			;c3d4
	inc a			;c3d5
	cp 00ch		;c3d6   ; hasta doce lineas por vuelta
	ld (0c3e8h),a		;c3d8   ; a pistolaVelocidad
	jr nz,pistola_pinta		;c3db
	xor a			;c3dd
	ld (0c3e7h),a		;c3de   ; a hayPistola
pistola_pinta:
	ex de,hl			;c3e1
	ld a,024h		;c3e2   ; la figura 36
	jp dibuja_figura		;c3e4   ; la figura 36

; ----------------------------------------------------------------------
; DATOS hayPistola: Hay una pistola por el aire
;   0xc3e7..0xc3e8  (1 bytes)
DATA_hayPistola:
	defb 000h	; c3e7

; ----------------------------------------------------------------------
; DATOS pistolaVelocidad: Lo que sube o baja
;   0xc3e8..0xc3e9  (1 bytes)
DATA_pistolaVelocidad:
	defb 000h	; c3e8

; ----------------------------------------------------------------------
; DATOS pistolaSitio: Columna y altura
;   0xc3e9..0xc3eb  (2 bytes)
DATA_pistolaSitio:
	defb 000h,000h	; c3e9

; ======================================================================
; CODIGO 0xc3eb..0xc80d  (1058 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ----- El luchador -----
; ----------------------------------------------------------------------
luchador:
	pop hl			;c3eb
	push hl			;c3ec
	bit 7,(hl)		;c3ed
	jr nz,luchador_piensa		;c3ef   ; a luchador_piensa
	ld bc,00020h		;c3f1
	call pon_en_marcha		;c3f4
	jr luchador		;c3f7

; ----------------------------------------------------------------------
; Prepara la ficha HL. B, su primera figura; C, la altura. Lo que se suma a la columna 64 viene en la ficha
; ----------------------------------------------------------------------
pon_en_marcha:
	set 7,(hl)		;c3f9   ; en marcha
	inc hl			;c3fb
	ld a,(hl)			;c3fc   ; donde entra, contado desde la columna 64
	inc hl			;c3fd
	inc hl			;c3fe
	inc hl			;c3ff
	inc hl			;c400
	ex de,hl			;c401
	ld hl,(0d0b7h)		;c402   ; columnaRecorrido
	call suma_signo		;c405
	ex de,hl			;c408
	ld (hl),e			;c409   ; su columna
	inc hl			;c40a
	ld (hl),d			;c40b   ; y su altura
	inc hl			;c40c
	ld (hl),c			;c40d
	inc hl			;c40e
	ld (hl),000h		;c40f   ; sin accion
	inc hl			;c411
	inc hl			;c412
	inc hl			;c413
	ld (hl),b			;c414   ; su primera figura
	push hl			;c415
	call columna_en_ventana		;c416
	pop hl			;c419   ; y donde cae en la ventana
	inc hl			;c41a
	ld (hl),e			;c41b
	inc hl			;c41c
	xor a			;c41d
	ld (hl),a			;c41e
	inc hl			;c41f   ; los tres ultimos, a cero
	ld (hl),a			;c420
	inc hl			;c421
	ld (hl),a			;c422
	ret			;c423
luchador_piensa:
	push hl			;c424
	pop ix		;c425
	ld hl,(0d0b7h)		;c427   ; no puede estar mas alla de la columna que entra
	ld e,(ix+005h)		;c42a   ; su columna
	ld d,(ix+006h)		;c42d   ; su columna, el byte alto
	call compara_hl_de		;c430
	jr nc,luchador_aprende		;c433
	ld (ix+005h),l		;c435   ; a su columna
	ld (ix+006h),h		;c438   ; a su columna, el byte alto
luchador_aprende:
	ld a,(ix+003h)		;c43b   ; habilidad
	cp 064h		;c43e   ; con 100 de habilidad ya no aprende
	jr nc,luchador_elige		;c440   ; si habilidad >= 100
	inc (ix+00fh)		;c442   ; cada 256 vueltas en pantalla
	jr nz,luchador_elige		;c445   ; si vueltas en pantalla no es 0
	ld (ix+003h),0ffh		;c447   ; la habilidad salta a 255: ya no falla casi nunca
luchador_elige:
	ld a,(ix+008h)		;c44b   ; su accion
	or a			;c44e
	jp nz,luchador_sigue		;c44f   ; si su accion no es 0
	jr luchador_bala		;c452

; ----------------------------------------------------------------------
; Las acciones: 1, avanza; 2, retrocede; 3, se agacha; 4, quieto; 5, 6 y 7, golpes alto, medio y agachado; 8, los dos seguidos
; ----------------------------------------------------------------------
luchador_empieza:
	ld (ix+008h),a		;c454   ; a su accion
	ld hl,0c833h		;c457   ; guionesLuchador
	call busca_guion		;c45a   ; guionesLuchador
	ld (ix+009h),l		;c45d   ; a su guion
	ld (ix+00ah),h		;c460   ; a su guion, el byte alto
	jp luchador_sigue		;c463
luchador_bala:
	ld a,(0cad7h)		;c466   ; con una bala cerca, se agacha
	or a			;c469
	jr z,luchador_huye		;c46a   ; si balaPaso es 0
	call bala_donde		;c46c
	ld a,e			;c46f
	add a,009h		;c470   ; nueve columnas de margen
	sub (ix+00ch)		;c472   ; su columna en la ventana
	cp 00dh		;c475   ; de tres columnas por detras a nueve por delante
	jr nc,luchador_huye		;c477
	ld a,003h		;c479
	jr luchador_empieza		;c47b
luchador_huye:
	ld a,(ix+00dh)		;c47d   ; este dato se pone a cero y nadie lo cambia: 0xC4A6 no se usa
	or a			;c480
	jr nz,luchador_se_aparta		;c481   ; si 13: siempre 0 no es 0
	call distancia		;c483
	cp 007h		;c486   ; a menos de siete, los dos golpes
	jr c,luchador_dos_golpes		;c488   ; si lo que los separa < 7: a luchador_dos_golpes
	cp 00ch		;c48a   ; de 7 a 11, pelea
	jr c,luchador_pelea		;c48c   ; si lo que los separa < 12: a luchador_pelea
	cp 010h		;c48e   ; de 12 a 15, anda
	jr c,luchador_anda		;c490   ; si lo que los separa < 16
	cp 01ch		;c492   ; de 16 a 27, vigila las patadas
	jr c,luchador_patadas		;c494   ; si lo que los separa < 28: a luchador_patadas
	cp 064h		;c496   ; si lo han pasado de largo, los dos golpes
	jr nc,luchador_dos_golpes		;c498   ; si lo que los separa >= 100
luchador_anda:
	ld a,r		;c49a   ; 0, 1, 2 o 3
	rrca			;c49c
	and 003h		;c49d
	ld a,001h		;c49f   ; avanza tres de cada cuatro veces
	jr nz,luchador_empieza		;c4a1   ; si un numero al azar (de 0 a 3) no es 0: a luchador_empieza
	inc a			;c4a3   ; y retrocede la otra
	jr luchador_empieza		;c4a4   ; a luchador_empieza
luchador_se_aparta:
	call distancia		;c4a6
	cp 018h		;c4a9
	jr c,luchador_se_aparta_2		;c4ab   ; si lo que los separa < 24
	ld (ix+00dh),000h		;c4ad   ; a 13: siempre 0
	jr luchador_golpea		;c4b1
luchador_se_aparta_2:
	ld a,002h		;c4b3
	jr luchador_empieza		;c4b5   ; a luchador_empieza
luchador_dos_golpes:
	ld a,008h		;c4b7
	jr luchador_empieza		;c4b9   ; a luchador_empieza
luchador_pelea:
	ld a,(0ba9dh)		;c4bb   ; accion
	cp 007h		;c4be   ; ante el golpe hacia delante
	ld e,003h		;c4c0   ; se agacha
	jr z,luchador_se_protege		;c4c2   ; si accion es 7
	ld a,(0baa0h)		;c4c4   ; agachado
	or a			;c4c7
	ld e,002h		;c4c8   ; ante uno agachado, retrocede
	jr nz,luchador_se_protege		;c4ca   ; si agachado no es 0
luchador_golpea:
	ld a,r		;c4cc
	and 003h		;c4ce
	add a,005h		;c4d0   ; un golpe al azar: 5, 6 o 7, y el 7 el doble de veces
	cp 008h		;c4d2
	jr nz,luchador_golpea_ya		;c4d4   ; si un numero al azar (de 0 a 3) + 5 no es 8
	dec a			;c4d6   ; el 8 pasa a ser el 7
luchador_golpea_ya:
	ld e,a			;c4d7
	call con_habilidad		;c4d8   ; si el azar no pasa de su habilidad
	jp c,luchador_empieza		;c4db   ; si el azar es menor que su habilidad
	ld a,r		;c4de
	rrca			;c4e0
	and 001h		;c4e1   ; 0 o 1
	add a,003h		;c4e3   ; y si no, se agacha o se queda quieto
	jp luchador_empieza		;c4e5
luchador_se_protege:
	call con_habilidad		;c4e8
	jp c,luchador_empieza		;c4eb   ; si el azar es menor que su habilidad
	jr luchador_golpea		;c4ee
luchador_patadas:
	ld a,(0ba9dh)		;c4f0   ; accion
	cp 00bh		;c4f3   ; patada corta: se agacha
	ld e,003h		;c4f5
	jr z,luchador_patadas_2		;c4f7   ; si accion es 11
	cp 00dh		;c4f9   ; patada en el aire: tambien
	jr z,luchador_patadas_2		;c4fb   ; si accion es 13
	cp 00ch		;c4fd
	ld e,002h		;c4ff   ; patada alta: retrocede
	jr z,luchador_patadas_2		;c501   ; si accion es 12
	jr luchador_anda		;c503   ; a luchador_anda
luchador_patadas_2:
	call con_habilidad		;c505
	jp c,luchador_empieza		;c508   ; si el azar es menor que su habilidad
	jp luchador_anda		;c50b
luchador_sigue:
	ld a,002h		;c50e   ; sus golpes son de la clase 2, y su muerte, la accion 12
	ld b,00ch		;c510
	ld c,000h		;c512   ; sus figuras estan desde la primera
	jr sigue_guion		;c514
distancia:
	ld l,(ix+005h)		;c516   ; su columna menos la del protagonista; HL, la suya
	ld h,(ix+006h)		;c519   ; su columna, el byte alto
	ld de,(0ba95h)		;c51c   ; columnaProta
	and a			;c520
	push hl			;c521
	sbc hl,de		;c522
	ld a,l			;c524   ; el byte bajo: de lejos da la vuelta
	pop hl			;c525
	ret			;c526

; ----------------------------------------------------------------------
; Carry si un numero al azar, de 0 a 255, es menor que su habilidad. Devuelve en A la accion que traia E
; ----------------------------------------------------------------------
con_habilidad:
	call azar		;c527
	cp (ix+003h)		;c52a   ; habilidad
	ld a,e			;c52d
	ret			;c52e
suma_signo:
	push de			;c52f   ; HL mas A, con signo
	ld e,a			;c530
	xor a			;c531
	bit 7,e		;c532
	jr z,suma_signo_2		;c534
	cpl			;c536
suma_signo_2:
	ld d,a			;c537
	add hl,de			;c538
	pop de			;c539
	ret			;c53a

; ----------------------------------------------------------------------
; Una fila del guion del enemigo. A, la clase de sus golpes; B, la accion de morir; C, su primera figura
; ----------------------------------------------------------------------
sigue_guion:
	ld (0c595h),a		;c53b   ; los dos, dentro de las instrucciones de abajo
	ld a,c			;c53e   ; los guarda dentro del propio programa
	ld (sigue_guion_pinta+1),a		;c53f   ; escribe dentro de la instruccion de 0xC5CE
	ld l,(ix+009h)		;c542   ; su guion
	ld h,(ix+00ah)		;c545   ; su guion, el byte alto
	ld de,0c954h		;c548   ; el gigante acaba de dar las dos primeras series de punietazos?
	call compara_hl_de		;c54b
	jr nz,sigue_guion_fila		;c54e
	xor a			;c550   ; suelta al protagonista
	ld (0c80dh),a		;c551   ; a accionForzada
sigue_guion_fila:
	ld a,(hl)			;c554   ; figura, avance y altura, como los del protagonista
	inc hl			;c555
	ld e,(hl)			;c556
	inc hl			;c557
	ld d,(hl)			;c558
	inc hl			;c559
	ld (ix+009h),l		;c55a   ; a su guion
	ld (ix+00ah),h		;c55d   ; a su guion, el byte alto
	bit 7,a		;c560   ; la ultima
	res 7,a		;c562
	jr z,sigue_guion_golpe		;c564
	push af			;c566
	ld a,(ix+008h)		;c567   ; su accion
	cp b			;c56a   ; era la de morir?
	jr nz,sigue_guion_acaba		;c56b
	pop af			;c56d
	pop hl			;c56e
	ld (hl),000h		;c56f   ; ficha libre
	jp enemigo_siguiente_2		;c571
sigue_guion_acaba:
	xor a			;c574
	ld (ix+008h),a		;c575   ; a su accion
	pop af			;c578
sigue_guion_golpe:
	bit 6,a		;c579   ; da un golpe en esta fila
	res 6,a		;c57b
	jr z,sigue_guion_mueve		;c57d
	ld c,(hl)			;c57f   ; donde
	inc hl			;c580
	ld b,(hl)			;c581
	inc hl			;c582
	ld (ix+009h),l		;c583   ; a su guion
	ld (ix+00ah),h		;c586   ; a su guion, el byte alto
	push af			;c589
	ld l,(ix+00ch)		;c58a   ; su columna en la ventana
	ld h,(ix+007h)		;c58d   ; su altura
	add hl,bc			;c590   ; mas donde esta el
	ld (0c830h),hl		;c591   ; a sitioGolpeEnemigo
	ld a,001h		;c594   ; de que clase: el numero lo escribe 0xC53B
	ld (0c832h),a		;c596   ; a golpeEnemigo
	pop af			;c599
sigue_guion_mueve:
	push af			;c59a
	ld a,e			;c59b
	ld l,(ix+005h)		;c59c   ; su columna
	ld h,(ix+006h)		;c59f   ; su columna, el byte alto
	call suma_signo		;c5a2
	push de			;c5a5
	ld (ix+005h),l		;c5a6   ; a su columna
	ld (ix+006h),h		;c5a9   ; a su columna, el byte alto
	ex de,hl			;c5ac
	call columna_en_ventana		;c5ad
	ld (ix+00ch),e		;c5b0   ; a su columna en la ventana
	ld d,(ix+007h)		;c5b3   ; su altura
	pop hl			;c5b6
	ld a,d			;c5b7
	add a,h			;c5b8   ; la altura de la ficha mas la de la fila
	ld d,a			;c5b9
	pop af			;c5ba
	bit 5,a		;c5bb   ; no se ve en esta fila
	res 5,a		;c5bd
	ld (ix+00bh),a		;c5bf   ; la figura, para saber si esta agachado
	ld hl,(0cb69h)		;c5c2
	push hl			;c5c5
	jr z,sigue_guion_pinta		;c5c6
	ld hl,0cf3fh		;c5c8   ; parpadea
	ld (0cb69h),hl		;c5cb   ; escribe dentro de la instruccion de 0xCB68
sigue_guion_pinta:
	add a,000h		;c5ce   ; su primera figura la escribe 0xC53E
	call dibuja_figura		;c5d0
	pop hl			;c5d3
	ld (0cb69h),hl		;c5d4   ; escribe dentro de la instruccion de 0xCB68
	jp enemigo_siguiente		;c5d7

; ----------------------------------------------------------------------
; ===== LOS GOLPES =====
; ----------------------------------------------------------------------
golpes:
	ld a,(0c82fh)		;c5da   ; ha golpeado el protagonista en esta vuelta?
	or a			;c5dd
	jp z,golpes_al_protagonista		;c5de   ; si golpeProta es 0
	ld ix,0bf62h		;c5e1   ; fichas
	ld de,00010h		;c5e5   ; 16 bytes por ficha
	ld b,003h		;c5e8   ; los tres enemigos
golpes_enemigo:
	push bc			;c5ea
	push de			;c5eb
	ld a,(ix+000h)		;c5ec   ; tipo
	res 7,a		;c5ef
	or a			;c5f1
	jp z,golpes_siguiente		;c5f2   ; si tipo es 0
	cp 004h		;c5f5   ; a la bomba no se le puede dar
	jp z,golpes_siguiente		;c5f7   ; si tipo es 4
	cp 002h		;c5fa   ; el pistolero
	jr nz,golpes_gigante		;c5fc   ; si tipo no es 2
	call golpe_al_pistolero		;c5fe
	jp golpes_siguiente		;c601
golpes_gigante:
	cp 003h		;c604
	jr nz,golpes_luchador		;c606
	call golpe_al_gigante		;c608
	jp golpes_siguiente		;c60b
golpes_luchador:
	ld a,(ix+008h)		;c60e   ; su accion
	cp 00ch		;c611   ; ya se esta muriendo
	jr z,golpes_siguiente		;c613   ; si su accion es 12: a golpes_siguiente
	ld a,(0ba97h)		;c615   ; sitioGolpe
	sub (ix+00ch)		;c618   ; su columna en la ventana
	add a,002h		;c61b   ; de dos columnas por delante a cinco por detras
	cp 008h		;c61d   ; de 0 a 7
	jr nc,golpes_siguiente		;c61f   ; si sitioGolpe - su columna en la ventana + 2 >= 8: a golpes_siguiente
	ld a,(0ba98h)		;c621   ; un golpe por encima de su cabeza no le da
	cp 020h		;c624
	jr c,golpes_siguiente		;c626   ; a golpes_siguiente
	ld c,000h		;c628   ; de momento, de pie
	ld a,(ix+00bh)		;c62a   ; agachado?
	cp 017h		;c62d   ; las tres figuras de agachado: 23, 26 y 29
	jr z,golpes_luchador_agachado		;c62f   ; si su figura es 23
	cp 01ah		;c631
	jr z,golpes_luchador_agachado		;c633   ; si su figura es 26
	cp 01dh		;c635
	jr nz,golpes_luchador_si		;c637   ; si su figura no es 29
golpes_luchador_agachado:
	ld a,(0ba98h)		;c639   ; entonces hay que golpear mas abajo
	cp 030h		;c63c
	jr c,golpes_siguiente		;c63e   ; a golpes_siguiente
	ld c,001h		;c640   ; agachado
golpes_luchador_si:
	dec (ix+004h)		;c642   ; un golpe menos
	call suena_golpe		;c645
	ld hl,00002h		;c648   ; 200 puntos
	call suma_puntos		;c64b   ; 200 puntos
	ld a,00ch		;c64e   ; el ultimo: cae
	jr z,golpes_luchador_guion		;c650
	rr c		;c652
	jr nc,golpes_luchador_donde		;c654   ; agachado o de pie
	ld a,00bh		;c656   ; encaja agachado
	jr golpes_luchador_guion		;c658
golpes_luchador_donde:
	ld a,(0ba98h)		;c65a
	cp 030h		;c65d
	ld a,009h		;c65f   ; encaja arriba
	jr c,golpes_luchador_guion		;c661
	inc a			;c663   ; o en el cuerpo
golpes_luchador_guion:
	ld hl,0c833h		;c664   ; guionesLuchador
	ld (ix+008h),a		;c667   ; a su accion
	push af			;c66a
	call busca_guion		;c66b   ; guionesLuchador
	ld (ix+009h),l		;c66e   ; a su guion
	ld (ix+00ah),h		;c671   ; a su guion, el byte alto
	pop af			;c674
	cp 00ch		;c675
	call z,suena_caida		;c677
	ld a,03fh		;c67a   ; la estrella del golpe
	ld de,(0ba97h)		;c67c   ; sitioGolpe
	call dibuja_figura		;c680   ; la figura 63
	pop de			;c683
	pop bc			;c684
	jr golpes_al_protagonista		;c685
golpes_siguiente:
	pop de			;c687
	pop bc			;c688
	add ix,de		;c689
	dec b			;c68b
	jp nz,golpes_enemigo		;c68c
golpes_al_protagonista:
	xor a			;c68f
	ld (0c82fh),a		;c690   ; a golpeProta
	ld a,(0ba9dh)		;c693   ; accion
	cp 013h		;c696   ; si ya esta cayendo, nada
	jp z,golpes_fin		;c698   ; si accion es 19
	ld a,(0c832h)		;c69b   ; alguno le ha golpeado?
	or a			;c69e
	ret z			;c69f   ; si golpeEnemigo es 0
	cp 004h		;c6a0   ; la bomba?
	jr nz,golpes_al_protagonista_2		;c6a2   ; si golpeEnemigo no es 4
	push af			;c6a4
	ld a,005h		;c6a5   ; el estallido
	call toca_sonido		;c6a7
	pop af			;c6aa
	ld de,(0ba95h)		;c6ab   ; columnaProta
	call columna_en_ventana		;c6af   ; donde cae en la ventana columnaProta
	ld a,(0c830h)		;c6b2   ; sitioGolpeEnemigo
	sub e			;c6b5
	add a,003h		;c6b6   ; de tres columnas por detras a once por delante
	cp 00fh		;c6b8   ; de 0 a 14
	jp nc,golpes_fin		;c6ba
	ld a,013h		;c6bd   ; y cae: la bomba quita la vida entera
	jp accion_protagonista		;c6bf
golpes_al_protagonista_2:
	ld de,(0ba95h)		;c6c2   ; columnaProta
	call columna_en_ventana		;c6c6   ; donde cae en la ventana columnaProta
	ld a,(0c830h)		;c6c9   ; sitioGolpeEnemigo
	sub e			;c6cc
	sub 003h		;c6cd   ; de tres a ocho columnas por delante
	cp 006h		;c6cf   ; de 0 a 5
	jp nc,golpes_fin		;c6d1
	ld c,000h		;c6d4
	ld a,(0baa0h)		;c6d6   ; agachado, solo le dan los golpes bajos
	or a			;c6d9
	jr z,golpes_al_protagonista_si		;c6da   ; si agachado es 0
	ld a,(0c831h)		;c6dc
	cp 02bh		;c6df   ; un golpe por encima de la linea 43 le pasa por encima
	jp c,golpes_fin		;c6e1
	ld c,001h		;c6e4
golpes_al_protagonista_si:
	ld a,(0ba9ah)		;c6e6   ; energiaProta
	dec a			;c6e9   ; una bola menos
	ld (0ba9ah),a		;c6ea   ; a energiaProta
	push af			;c6ed
	push bc			;c6ee
	call pinta_energia		;c6ef
	call suena_golpe		;c6f2
	ld a,03eh		;c6f5   ; la estrella grande
	ld de,(0c830h)		;c6f7   ; sitioGolpeEnemigo
	call dibuja_figura		;c6fb   ; la figura 62
	ld a,020h		;c6fe   ; de vuelta al suelo
	ld (0ba99h),a		;c700   ; a alturaProta
	pop bc			;c703
	pop af			;c704
	ld a,013h		;c705
	jr z,accion_protagonista		;c707   ; era la ultima
	rr c		;c709
	jr nc,golpes_al_protagonista_donde		;c70b
	ld a,010h		;c70d   ; encaja agachado (16)
	jr accion_protagonista		;c70f
golpes_al_protagonista_donde:
	ld a,(0c831h)		;c711
	cp 032h		;c714
	ld a,00eh		;c716   ; encaja en la cara (14)
	jr c,accion_protagonista		;c718
	inc a			;c71a   ; o en el cuerpo (15)

; ----------------------------------------------------------------------
; Le cambia la accion al protagonista por la A
; ----------------------------------------------------------------------
accion_protagonista:
	ld hl,0b8f8h		;c71b   ; guionesProtagonista
	ld (0ba9dh),a		;c71e   ; a accion
	push af			;c721
	call busca_guion		;c722   ; guionesProtagonista
	ld (0ba9bh),hl		;c725   ; a pGuion
	pop af			;c728
	cp 013h		;c729   ; cae
	call z,suena_caida		;c72b
golpes_fin:
	xor a			;c72e
	ld (0c832h),a		;c72f   ; a golpeEnemigo
	ret			;c732
golpe_al_gigante:
	ld a,(ix+008h)		;c733   ; su accion
	cp 00ah		;c736   ; ya se esta muriendo
	ret z			;c738   ; si su accion es 10
	ld a,(0ba97h)		;c739   ; sitioGolpe
	sub (ix+00ch)		;c73c   ; su columna en la ventana
	cp 00ah		;c73f   ; a menos de diez columnas
	ret nc			;c741   ; si sitioGolpe - su columna en la ventana >= 10
	call suena_golpe		;c742   ; el golpe
	ld hl,00102h		;c745   ; 1.200 puntos
	call suma_puntos		;c748   ; 1200 puntos
	xor a			;c74b   ; suelta al protagonista
	ld (0c80dh),a		;c74c   ; a accionForzada
	ld a,03fh		;c74f   ; la estrella
	ld de,(0ba97h)		;c751   ; sitioGolpe
	call dibuja_figura		;c755   ; la figura 63
	ld a,(ix+008h)		;c758   ; su accion
	cp 008h		;c75b   ; cubierto, no le hace nada
	ret z			;c75d   ; si su accion es 8
	ld e,008h		;c75e   ; un golpe por encima de la linea 32, o sea la patada en el aire, vale por ocho
	ld a,(0ba98h)		;c760
	cp 020h		;c763
	jr c,golpe_al_gigante_resta		;c765
	ld e,001h		;c767   ; los demas, por uno
golpe_al_gigante_resta:
	ld a,(ix+004h)		;c769   ; golpes que aguanta
	sub e			;c76c   ; lo que le queda
	ld (ix+004h),a		;c76d   ; a golpes que aguanta
	jr z,gigante_muerto		;c770
	jr c,gigante_muerto		;c772
	dec e			;c774   ; con uno, ni se inmuta
	ret z			;c775
	ld a,009h		;c776   ; con ocho, se tambalea
	ld hl,0c8fdh		;c778   ; guionesGigante
	ld (ix+008h),a		;c77b   ; a su accion
	call busca_guion		;c77e   ; guionesGigante
	ld (ix+009h),l		;c781   ; a su guion
	ld (ix+00ah),h		;c784   ; a su guion, el byte alto
	ret			;c787
gigante_muerto:
	xor a			;c788   ; el decorado vuelve a correr
	ld (0c80eh),a		;c789   ; a decoradoParado
	ld hl,00a00h		;c78c   ; 10.000 puntos
	call suma_puntos		;c78f   ; 10000 puntos
	ld a,00ah		;c792
	ld hl,0c8fdh		;c794   ; guionesGigante
pon_accion_enemigo:
	ld (ix+008h),a		;c797   ; a su accion
	call busca_guion		;c79a
	ld (ix+009h),l		;c79d   ; a su guion
	ld (ix+00ah),h		;c7a0   ; a su guion, el byte alto
	xor a			;c7a3   ; el sonido 0: la caida
	jp toca_sonido		;c7a4
golpe_al_pistolero:
	ld a,(ix+008h)		;c7a7   ; su accion
	cp 006h		;c7aa   ; ya se esta muriendo
	ret z			;c7ac   ; si su accion es 6
	ld a,(0ba97h)		;c7ad   ; sitioGolpe
	sub (ix+00ch)		;c7b0   ; su columna en la ventana
	cp 006h		;c7b3   ; a menos de seis columnas
	ret nc			;c7b5   ; si sitioGolpe - su columna en la ventana >= 6
	xor a			;c7b6   ; suelta al protagonista
	ld (0c80dh),a		;c7b7   ; a accionForzada
	call suena_golpe		;c7ba
	ld hl,00005h		;c7bd   ; 500 puntos
	call suma_puntos		;c7c0   ; 500 puntos
	ld a,03fh		;c7c3
	ld de,(0ba97h)		;c7c5   ; sitioGolpe
	call dibuja_figura		;c7c9   ; la figura 63
	dec (ix+004h)		;c7cc   ; golpes que aguanta
	ld a,005h		;c7cf
	jr nz,golpe_al_pistolero_2		;c7d1   ; si golpes que aguanta no es 0
	inc a			;c7d3
	ld hl,00400h		;c7d4   ; el ultimo: 4.000 mas
	call suma_puntos		;c7d7   ; 4000 puntos
	ld hl,0ca72h		;c7da   ; guionesPistolero
	jr pon_accion_enemigo		;c7dd   ; a pon_accion_enemigo
golpe_al_pistolero_2:
	ld (ix+008h),a		;c7df   ; a su accion
	ld hl,0ca72h		;c7e2   ; guionesPistolero
	call busca_guion		;c7e5   ; guionesPistolero
	ld (ix+009h),l		;c7e8   ; a su guion
	ld (ix+00ah),h		;c7eb   ; a su guion, el byte alto
	bit 0,(ix+003h)		;c7ee   ; tiene la pistola?
	ret z			;c7f2   ; si el bit 0 de habilidad es 0
	res 0,(ix+003h)		;c7f3   ; se le cae
	ld a,001h		;c7f7
	ld (0c3e7h),a		;c7f9   ; a hayPistola
	ld a,0fch		;c7fc   ; sube al principio
	ld (0c3e8h),a		;c7fe   ; a pistolaVelocidad
	ld a,(ix+00ch)		;c801
	sub 005h		;c804   ; cinco columnas a su izquierda
	ld l,a			;c806
	ld h,028h		;c807   ; linea 40
	ld (0c3e9h),hl		;c809   ; a pistolaSitio
	ret			;c80c

; ----------------------------------------------------------------------
; DATOS accionForzada: La accion a la que obliga quien lo sujeta: 17, el
;   pistolero; 18, el gigante; 0, nadie
;   0xc80d..0xc80e  (1 bytes)
DATA_accionForzada:
	defb 000h	; c80d

; ----------------------------------------------------------------------
; DATOS decoradoParado: Con 1, hay un gigante y el decorado no corre
;   0xc80e..0xc80f  (1 bytes)
DATA_decoradoParado:
	defb 000h	; c80e

; ======================================================================
; CODIGO 0xc80f..0xc82f  (32 bytes)
; ======================================================================


suena_golpe:
	push af			;c80f
	push bc			;c810
	ld a,r		;c811
	and 001h		;c813   ; 0 o 1
	add a,003h		;c815   ; el 3 o el 4, al azar
	call toca_sonido		;c817
	pop bc			;c81a
	pop af			;c81b
	ret			;c81c
suena_caida:
	push af			;c81d
	xor a			;c81e
	call toca_sonido		;c81f
	pop af			;c822
	ret			;c823
busca_guion:
	dec a			;c824   ; HL, la tabla; A, la accion, desde el 1. Devuelve en HL su guion
	add a,a			;c825   ; dos bytes por accion
	ld e,a			;c826
	ld d,000h		;c827
	add hl,de			;c829
	ld a,(hl)			;c82a   ; HL = la palabra que hay ahi
	inc hl			;c82b
	ld h,(hl)			;c82c
	ld l,a			;c82d
	ret			;c82e

; ----------------------------------------------------------------------
; DATOS golpeProta: El protagonista ha dado un golpe en esta vuelta
;   0xc82f..0xc830  (1 bytes)
DATA_golpeProta:
	defb 000h	; c82f

; ----------------------------------------------------------------------
; DATOS sitioGolpeEnemigo: Donde ha caido el del enemigo: columna y altura
;   0xc830..0xc832  (2 bytes)
DATA_sitioGolpeEnemigo:
	defb 000h,000h	; c830

; ----------------------------------------------------------------------
; DATOS golpeEnemigo: Su clase: 1, pistolero; 2, luchador o gigante; 4, bomba
;   0xc832..0xc833  (1 bytes)
DATA_golpeEnemigo:
	defb 000h	; c832

; ----------------------------------------------------------------------
; DATOS guionesLuchador: Las doce acciones del luchador
;   0xc833..0xc84b  (24 bytes)
DATA_guionesLuchador:
	defw 0c84bh,0c854h,0c85dh,0c866h,0c86ch,0c87ah,0c888h,0c899h	; c833
	defw 0c8b8h,0c8c7h,0c8d6h,0c8e2h	; c843

; ----------------------------------------------------------------------
; DATOS guionesLuchadorDatos: Sus guiones, como los de 0xB91E
;   0xc84b..0xc8fd  (178 bytes)
DATA_guionesLuchadorDatos:
	defb 014h,0ffh,000h,015h,0ffh,000h,096h,0ffh,000h	; c84b  .........
	defb 016h,001h,000h,015h,001h,000h,094h,001h,000h	; c854  .........
	defb 017h,000h,000h,017h,000h,000h,097h,000h,000h	; c85d  .........
	defb 014h,000h,000h,094h,000h,000h,058h,000h,000h	; c866  ......X..
	defb 0fbh,00ah,018h,000h,000h,018h,000h,000h,094h	; c86f  .........
	defb 000h,000h,059h,000h,000h,0fbh,014h,019h,000h	; c878  ..Y......
	defb 000h,019h,000h,000h,094h,000h,000h,017h,000h	; c881  .........
	defb 000h,01ah,000h,000h,05ah,000h,000h,0fbh,018h	; c88a  ....Z....
	defb 01ah,000h,000h,097h,000h,000h,058h,000h,000h	; c893  ......X..
	defb 001h,00ah,058h,000h,000h,0fbh,00ah,058h,000h	; c89c  ..X....X.
	defb 000h,000h,00ah,014h,000h,000h,059h,000h,000h	; c8a5  ......Y..
	defb 0feh,014h,059h,000h,000h,0fbh,014h,099h,000h	; c8ae  ..Y......
	defb 000h,01bh,001h,000h,01bh,003h,000h,01bh,002h	; c8b7  .........
	defb 000h,01bh,001h,000h,094h,000h,000h,01ch,001h	; c8c0  .........
	defb 000h,01ch,003h,000h,01ch,002h,000h,01ch,001h	; c8c9  .........
	defb 000h,094h,000h,000h,01dh,001h,000h,01dh,002h	; c8d2  .........
	defb 000h,01dh,001h,000h,097h,000h,000h,014h,001h	; c8db  .........
	defb 000h,034h,001h,000h,014h,001h,000h,034h,001h	; c8e4  .4.....4.
	defb 000h,014h,000h,000h,034h,000h,000h,014h,000h	; c8ed  ....4....
	defb 000h,034h,000h,000h,094h,000h,000h	; c8f6

; ----------------------------------------------------------------------
; DATOS guionesGigante: Las trece acciones del gigante
;   0xc8fd..0xc917  (26 bytes)
DATA_guionesGigante:
	defw 0c917h,0c91dh,0c923h,0c968h,0c9a6h,0c9bfh,0c99ah,0c9ceh	; c8fd
	defw 0c9ddh,0c9e9h,0ca04h,0ca19h,0c97ch	; c90d

; ----------------------------------------------------------------------
; DATOS guionesGiganteDatos: Sus guiones. El 7 no tiene fin propio: sigue por
;   el 5
;   0xc917..0xca22  (267 bytes)
DATA_guionesGiganteDatos:
	defb 001h,0ffh,000h,080h,0ffh,000h,001h,001h,000h	; c917  .........
	defb 080h,001h,000h,008h,000h,000h,008h,000h,000h	; c920  .........
	defb 008h,000h,000h,049h,000h,000h,0fdh,01ch,009h	; c929  ...I.....
	defb 000h,000h,009h,000h,000h,008h,000h,000h,008h	; c932  .........
	defb 000h,000h,008h,000h,000h,049h,000h,000h,0fdh	; c93b  .....I...
	defb 01ch,009h,000h,000h,009h,000h,000h,008h,000h	; c944  .........
	defb 000h,008h,000h,000h,008h,000h,000h,049h,000h	; c94d  .......I.
	defb 000h,0fdh,01ch,007h,000h,000h,007h,000h,000h	; c956  .........
	defb 000h,001h,000h,001h,001h,000h,080h,001h,000h	; c95f  .........
	defb 008h,000h,000h,008h,000h,000h,047h,000h,000h	; c968  ......G..
	defb 0f9h,01ch,007h,000h,000h,007h,000h,000h,080h	; c971  .........
	defb 000h,000h,004h,0feh,0fch,004h,0feh,0feh,004h	; c97a  .........
	defb 0feh,002h,004h,0feh,004h,001h,001h,000h,000h	; c983  .........
	defb 000h,000h,001h,001h,000h,000h,000h,000h,001h	; c98c  .........
	defb 001h,000h,080h,001h,000h,005h,0feh,0fch,005h	; c995  .........
	defb 0feh,0feh,005h,0feh,002h,005h,0feh,004h,006h	; c99e  .........
	defb 000h,000h,006h,000h,000h,047h,000h,000h,0f9h	; c9a7  .....G...
	defb 01ch,047h,000h,000h,0f9h,01ch,007h,000h,000h	; c9b0  .G.......
	defb 007h,000h,000h,087h,000h,000h,004h,0feh,0fch	; c9b9  .........
	defb 004h,0feh,0feh,004h,0feh,002h,004h,0feh,004h	; c9c2  .........
	defb 080h,000h,000h,003h,000h,000h,003h,000h,000h	; c9cb  .........
	defb 003h,000h,000h,003h,000h,000h,080h,000h,000h	; c9d4  .........
	defb 002h,001h,000h,002h,000h,000h,002h,000h,000h	; c9dd  .........
	defb 080h,000h,000h,000h,001h,000h,020h,001h,000h	; c9e6  ...... ..
	defb 000h,001h,000h,020h,000h,000h,000h,000h,000h	; c9ef  ... .....
	defb 020h,000h,000h,000h,000h,000h,020h,000h,000h	; c9f8   ..... ..
	defb 080h,000h,000h,008h,000h,000h,047h,000h,000h	; ca01  ......G..
	defb 0ffh,01ch,047h,000h,000h,001h,01ch,047h,000h	; ca0a  ..G....G.
	defb 000h,0fdh,01ch,080h,000h,000h,000h,000h,000h	; ca13  .........
	defb 000h,000h,000h,080h,000h,000h	; ca1c

; ----------------------------------------------------------------------
; DATOS guionesBomba: Las tres de la bomba: lejos, volando y en el suelo
;   0xca22..0xca28  (6 bytes)
DATA_guionesBomba:
	defw 0ca28h,0ca40h,0ca43h	; ca22  -> DATA_guionesBombaDatos 0xca40 0xca43

; ----------------------------------------------------------------------
; DATOS guionesBombaDatos: Sus guiones
;   0xca28..0xca72  (74 bytes)
DATA_guionesBombaDatos:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h	; ca28  .........
	defb 000h,000h,000h,001h,000h,000h,001h,000h,000h	; ca31  .........
	defb 001h,000h,000h,081h,000h,000h,082h,000h,000h	; ca3a  .........
	defb 004h,000h,000h,004h,000h,000h,003h,000h,000h	; ca43  .........
	defb 003h,000h,000h,004h,000h,000h,004h,000h,000h	; ca4c  .........
	defb 003h,000h,000h,003h,000h,000h,004h,000h,000h	; ca55  .........
	defb 004h,000h,000h,045h,000h,000h,000h,000h,005h	; ca5e  ...E.....
	defb 000h,000h,006h,000h,000h,007h,000h,000h,087h	; ca67  .........
	defb 000h,000h	; ca70

; ----------------------------------------------------------------------
; DATOS guionesPistolero: Las seis del pistolero
;   0xca72..0xca7e  (12 bytes)
DATA_guionesPistolero:
	defw 0ca7eh,0ca87h,0ca90h,0ca99h,0cab0h,0cabch	; ca72

; ----------------------------------------------------------------------
; DATOS guionesPistoleroDatos: Sus guiones
;   0xca7e..0xcad7  (89 bytes)
DATA_guionesPistoleroDatos:
	defb 000h,002h,000h,001h,002h,000h,082h,002h,000h	; ca7e  .........
	defb 003h,001h,000h,004h,001h,000h,085h,001h,000h	; ca87  .........
	defb 003h,000h,000h,003h,000h,000h,083h,000h,000h	; ca90  .........
	defb 00bh,000h,000h,00bh,000h,000h,00bh,000h,000h	; ca99  .........
	defb 04ch,000h,000h,007h,01eh,00ch,000h,000h,00ch	; caa2  L........
	defb 000h,000h,08ch,000h,000h,00dh,0feh,000h,00dh	; caab  .........
	defb 0feh,000h,00dh,0ffh,000h,080h,0ffh,000h,000h	; cab4  .........
	defb 0ffh,000h,020h,0ffh,000h,000h,0ffh,000h,020h	; cabd  .. ..... 
	defb 0ffh,000h,000h,000h,000h,020h,000h,000h,000h	; cac6  ..... ...
	defb 000h,000h,020h,000h,000h,080h,000h,000h	; cacf  .. .....

; ----------------------------------------------------------------------
; DATOS balaPaso: Por donde va la bala, de 1 a 15; 0, no hay
;   0xcad7..0xcad8  (1 bytes)
DATA_balaPaso:
	defb 000h	; cad7

; ----------------------------------------------------------------------
; DATOS balaSitio: De donde ha salido: columna y altura
;   0xcad8..0xcada  (2 bytes)
DATA_balaSitio:
	defb 000h,000h	; cad8

; ======================================================================
; CODIGO 0xcada..0xcb6f  (149 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; La bala: tres columnas por vuelta, quince vueltas. Mata de un tiro, salvo que el protagonista este agachado
; ----------------------------------------------------------------------
bala:
	ld a,(0cad7h)		;cada   ; balaPaso
	or a			;cadd
	ret z			;cade   ; si balaPaso es 0
	push af			;cadf
	call bala_donde		;cae0   ; donde esta
	ld a,025h		;cae3   ; la figura de la bala
	call dibuja_figura		;cae5   ; la figura 37
	pop af			;cae8
	cp 004h		;cae9   ; en las tres primeras vueltas
	jr nc,bala_avanza		;caeb
	add a,025h		;caed   ; el fogonazo
	ld de,(0cad8h)		;caef   ; balaSitio
	call dibuja_figura		;caf3
bala_avanza:
	ld a,(0cad7h)		;caf6   ; balaPaso
	inc a			;caf9
	and 00fh		;cafa   ; a las quince vueltas se acaba
	ld (0cad7h),a		;cafc   ; a balaPaso
	ret z			;caff
	call bala_donde		;cb00
	push de			;cb03
	ld de,(0ba95h)		;cb04   ; columnaProta
	call columna_en_ventana		;cb08   ; donde cae en la ventana columnaProta
	pop hl			;cb0b   ; por la columna de la bala menos la suya
	ld a,l			;cb0c
	sub e			;cb0d
	add a,004h		;cb0e   ; a cuatro columnas o menos
	cp 008h		;cb10
	ret nc			;cb12
	ld a,(0ba9dh)		;cb13   ; si ya esta cayendo
	cp 013h		;cb16
	ret z			;cb18   ; si accion es 19
	ld a,(0baa0h)		;cb19   ; agachado se libra
	or a			;cb1c
	ret nz			;cb1d   ; si agachado no es 0
	ld a,020h		;cb1e   ; cae: la bala quita la vida entera
	ld (0ba99h),a		;cb20   ; a alturaProta
	ld a,013h		;cb23   ; la 19
	jp accion_protagonista		;cb25
bala_donde:
	dec a			;cb28
	ld c,a			;cb29   ; x 2
	add a,a			;cb2a   ; x 3
	add a,c			;cb2b
	ld hl,(0cad8h)		;cb2c   ; balaSitio
	call suma_a_hl		;cb2f
	ex de,hl			;cb32
	ret			;cb33

; ----------------------------------------------------------------------
; ===== LAS FIGURAS =====
; Una figura son varias piezas con mascara: numero de pieza (desde la 0x31), columna y linea, y 0xFF al acabar. A, la figura; D, la linea; E, la columna
; ----------------------------------------------------------------------
dibuja_figura:
	push ix		;cb34
	call figura		;cb36
	pop ix		;cb39
	ret			;cb3b
figura:
	add a,a			;cb3c
	ld hl,0cb6fh		;cb3d   ; figurasTabla
	call suma_a_hl		;cb40   ; el dato que toca de figurasTabla
	ld a,(hl)			;cb43   ; HL = la palabra que hay ahi
	inc hl			;cb44
	ld h,(hl)			;cb45
	ld l,a			;cb46
figura_pieza:
	ld a,(hl)			;cb47
	cp 0ffh		;cb48
	ret z			;cb4a
	add a,031h		;cb4b   ; las primeras 49 piezas son del decorado
	push de			;cb4d
	push af			;cb4e
	inc hl			;cb4f
	ld a,e			;cb50   ; columna
	add a,(hl)			;cb51
	bit 7,a		;cb52
	jr z,figura_linea		;cb54
	add a,050h		;cb56   ; si se sale por la izquierda, entra por el final de la linea de arriba: el bufer es seguido
	dec d			;cb58   ; a la linea de encima
figura_linea:
	ld e,a			;cb59
	inc hl			;cb5a
	ld a,d			;cb5b
	add a,(hl)			;cb5c
	ld d,a			;cb5d   ; mas la linea de la figura
	inc hl			;cb5e
	pop af			;cb5f
	push hl			;cb60
	ex de,hl			;cb61
	call pieza_recortada		;cb62   ; sus medidas, y el recorte por arriba y por abajo
	call guarda_fondo		;cb65   ; guarda lo que tapa
	call pinta_pieza_mascara		;cb68   ; y la pinta. Los guiones cambian esta direccion por la de un ret cuando no se tiene que ver
	pop hl			;cb6b
	pop de			;cb6c
	jr figura_pieza		;cb6d

; ----------------------------------------------------------------------
; DATOS figurasTabla: Las 67 figuras. La 17, la 18 y la 19 no existen
;   0xcb6f..0xcbf5  (134 bytes)
DATA_figurasTabla:
	defw 0cbf5h,0cbffh,0cc09h,0cc13h,0cc1dh,0cc27h,0cc31h,0cc3bh	; cb6f
	defw 0cc45h,0cc4fh,0cc56h,0cc5dh,0cc64h,0cc6eh,0cc7bh,0cc8bh	; cb7f
	defw 0cc98h,00000h,00000h,00000h,0ccabh,0ccb8h,0ccc2h,0cccfh	; cb8f
	defw 0ccd9h,0cce6h,0ccf3h,0ccfdh,0cd07h,0cd14h,0cd1eh,0cd2bh	; cb9f
	defw 0cd35h,0cd42h,0cd52h,0cd5fh,0cd6fh,0cd73h,0cd77h,0cd7bh	; cbaf
	defw 0cd7fh,0cd83h,0cd93h,0cda0h,0cdadh,0cdbah,0cdc7h,0cdd1h	; cbbf
	defw 0cddeh,0cdf1h,0ce04h,0ce11h,0ce1eh,0ce2eh,0ce3bh,0ce3fh	; cbcf
	defw 0ce43h,0ce47h,0ce4bh,0ce4fh,0ce53h,0ce57h,0ce5bh,0ce5fh	; cbdf
	defw 0ce63h,0ce6ah,0ce71h	; cbef

; ----------------------------------------------------------------------
; DATOS figurasDatos: Las piezas de cada figura
;   0xcbf5..0xce78  (643 bytes)
DATA_figurasDatos:
	defb 000h,0ffh,000h,00ah,001h,020h,001h,006h,010h,0ffh,000h,0ffh,000h,00bh,0ffh,020h	; cbf5  ..... ......... 
	defb 001h,006h,010h,0ffh,000h,0ffh,000h,00ch,0ffh,020h,001h,006h,010h,0ffh,002h,000h	; cc05  ......... ......
	defb 000h,00ch,000h,020h,003h,006h,010h,0ffh,004h,000h,000h,005h,0feh,008h,00ch,0ffh	; cc15  ... ............
	defb 020h,0ffh,006h,000h,000h,007h,006h,008h,00ch,0ffh,020h,0ffh,000h,0ffh,008h,001h	; cc25   ......... .....
	defb 006h,018h,00dh,0feh,028h,0ffh,004h,000h,008h,005h,0feh,010h,00dh,0feh,028h,0ffh	; cc35  ....(.........(.
	defb 006h,000h,008h,007h,006h,010h,00dh,0feh,028h,0ffh,008h,000h,000h,00bh,001h,020h	; cc45  ........(...... 
	defb 0ffh,009h,000h,000h,00ch,0ffh,020h,0ffh,008h,000h,008h,00dh,000h,028h,0ffh,000h	; cc55  ...... ......(..
	defb 000h,0fdh,001h,007h,00dh,00eh,002h,018h,0ffh,000h,000h,002h,001h,007h,012h,00fh	; cc65  ................
	defb 001h,020h,010h,006h,020h,0ffh,000h,000h,0fah,001h,007h,00ah,011h,002h,018h,012h	; cc75  . .. ...........
	defb 002h,028h,013h,002h,038h,0ffh,000h,000h,0fah,001h,007h,00ah,014h,001h,018h,010h	; cc85  .(..8...........
	defb 007h,018h,0ffh,000h,000h,0fah,001h,007h,00ah,014h,001h,018h,015h,00bh,008h,016h	; cc95  ................
	defb 007h,010h,017h,007h,018h,0ffh,02fh,000h,000h,030h,0feh,010h,029h,0feh,020h,02ah	; cca5  ....../..0..). *
	defb 0feh,030h,0ffh,02fh,000h,000h,030h,0feh,010h,02bh,0ffh,020h,0ffh,02fh,000h,000h	; ccb5  .0./..0..+. ./..
	defb 030h,0feh,010h,02ch,0feh,020h,02dh,0feh,030h,0ffh,02fh,000h,00bh,030h,0feh,01bh	; ccc5  0..,. -.0./..0..
	defb 02eh,0fdh,028h,0ffh,031h,0ffh,000h,032h,0fbh,008h,029h,0feh,020h,02ah,0feh,030h	; ccd5  ..(.1..2..). *.0
	defb 0ffh,033h,0ffh,000h,034h,0fbh,010h,029h,0feh,020h,02ah,0feh,030h,0ffh,031h,0ffh	; cce5  .3..4..). *.0.1.
	defb 00bh,032h,0fbh,013h,02eh,0fdh,028h,0ffh,035h,003h,000h,036h,0fdh,008h,02bh,0ffh	; ccf5  .2....(.5..6..+.
	defb 020h,0ffh,037h,0fdh,000h,038h,0fdh,008h,029h,0feh,020h,02ah,0feh,030h,0ffh,035h	; cd05   .7..8..). *.0.5
	defb 003h,00bh,036h,0fdh,013h,02eh,0fdh,028h,0ffh,01dh,000h,000h,01eh,0feh,010h,018h	; cd15  ..6....(........
	defb 001h,020h,019h,0ffh,030h,0ffh,01dh,000h,000h,01eh,0feh,010h,01ah,0ffh,020h,0ffh	; cd25  . ..0......... .
	defb 01dh,000h,000h,01eh,0feh,010h,01bh,001h,020h,01ch,0ffh,030h,0ffh,01fh,000h,000h	; cd35  ........ ..0....
	defb 020h,005h,008h,027h,008h,004h,018h,001h,020h,019h,0ffh,030h,0ffh,01fh,000h,000h	; cd45   ..'.... ..0....
	defb 020h,005h,008h,027h,008h,004h,01ah,0ffh,020h,0ffh,01fh,000h,000h,020h,005h,008h	; cd55   ..'.... .... ..
	defb 027h,008h,004h,01bh,001h,020h,01ch,0ffh,030h,0ffh,026h,000h,000h,0ffh,060h,000h	; cd65  '.... ..0.&...`.
	defb 000h,0ffh,05dh,000h,000h,0ffh,05eh,000h,000h,0ffh,05fh,000h,000h,0ffh,021h,000h	; cd75  ..]...^..._...!.
	defb 000h,022h,0feh,008h,018h,002h,020h,019h,000h,030h,028h,007h,008h,0ffh,023h,001h	; cd85  .".... ..0(...#.
	defb 000h,018h,002h,020h,019h,000h,030h,028h,007h,008h,0ffh,024h,0ffh,000h,025h,0fdh	; cd95  ... ..0(...$..%.
	defb 010h,018h,002h,020h,019h,000h,030h,0ffh,04fh,000h,000h,050h,0feh,018h,047h,0fdh	; cda5  ... ..0.O..P..G.
	defb 028h,048h,0fdh,048h,0ffh,04fh,000h,000h,050h,0feh,018h,049h,000h,028h,04ah,0feh	; cdb5  (H.H.O..P..I.(J.
	defb 030h,0ffh,053h,000h,000h,049h,001h,028h,04ah,0ffh,030h,0ffh,051h,0fdh,000h,052h	; cdc5  0.S..I.(J.0.Q..R
	defb 000h,020h,047h,0feh,028h,048h,0feh,048h,0ffh,04fh,000h,000h,050h,0feh,018h,04bh	; cdd5  . G.(H.H.O..P..K
	defb 0fch,021h,04ch,0fbh,029h,04dh,0f8h,031h,04eh,0f8h,039h,0ffh,059h,001h,000h,05ah	; cde5  .!L.)M.1N.9.Y..Z
	defb 001h,018h,04bh,0fch,021h,04ch,0fbh,029h,04dh,0f8h,031h,04eh,0f8h,039h,0ffh,059h	; cdf5  ..K.!L.)M.1N.9.Y
	defb 000h,000h,05ah,000h,018h,049h,001h,028h,04ah,0ffh,030h,0ffh,05bh,000h,000h,05ch	; ce05  ..Z..I.(J.0.[..\
	defb 0fch,010h,049h,001h,028h,04ah,0ffh,030h,0ffh,054h,0ffh,000h,055h,006h,008h,056h	; ce15  ..I.(J.0.T..U..V
	defb 0fdh,018h,049h,000h,028h,04ah,0feh,030h,0ffh,057h,000h,000h,058h,0fdh,010h,049h	; ce25  ..I.(J.0.W..X..I
	defb 000h,028h,04ah,0feh,030h,0ffh,039h,0fdh,0fch,0ffh,03ah,0fdh,0fch,0ffh,03bh,0fdh	; ce35  .(J.0.9...:...;.
	defb 0fch,0ffh,03ch,0fdh,0fch,0ffh,03dh,0fdh,0fch,0ffh,03eh,0feh,0ech,0ffh,03fh,0feh	; ce45  ..<...=...>...?.
	defb 0ech,0ffh,040h,0feh,0ech,0ffh,041h,0fdh,0f8h,0ffh,042h,0feh,0f8h,0ffh,043h,000h	; ce55  ..@...A...B...C.
	defb 000h,044h,00fh,000h,0ffh,043h,000h,000h,045h,00fh,000h,0ffh,043h,000h,000h,046h	; ce65  .D...C..E...C..F
	defb 00fh,000h,0ffh	; ce75

; ======================================================================
; CODIGO 0xce78..0xcf3c  (196 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL DECORADO =====
; ----------------------------------------------------------------------
prepara_fase:
	call borra_bufer		;ce78   ; el bufer, a cero
	xor a			;ce7b
	ld (0d0b6h),a		;ce7c   ; nada en pantalla todavia
	ld (0c80eh),a		;ce7f   ; a decoradoParado
	ld (0c80dh),a		;ce82   ; a accionForzada
	ld (0cad7h),a		;ce85   ; a balaPaso
	ld (0c3e7h),a		;ce88   ; a hayPistola
	ld (0bcb1h),a		;ce8b   ; a brilloLetra
	ld hl,(0d0b7h)		;ce8e   ; en que tercio del recorrido se ha quedado
	ld de,00141h		;ce91
	call compara_hl_de		;ce94   ; columnaRecorrido con la columna 0x141
	ld de,00000h		;ce97   ; fase 1: su principio, su decorado y sus enemigos
	ld bc,06991h		;ce9a   ; decoradoFase1
	ld ix,0bf9ah		;ce9d   ; salidasFase1
	jr c,prepara_fase_2		;cea1   ; si columnaRecorrido < 321
	ld de,00281h		;cea3   ; fase 2
	call compara_hl_de		;cea6   ; columnaRecorrido con la columna 0x281
	ld de,00140h		;cea9   ; su principio
	ld bc,06b49h		;ceac   ; decoradoFase2
	ld ix,0c011h		;ceaf   ; salidasFase2
	jr c,prepara_fase_2		;ceb3   ; si columnaRecorrido < 641
	ld de,00280h		;ceb5   ; fase 3
	ld bc,06d4ch		;ceb8   ; decoradoFase3
	ld ix,0c0a4h		;cebb   ; salidasFase3
prepara_fase_2:
	ld (0d0b7h),de		;cebf   ; a columnaRecorrido
	ld (0d0b2h),bc		;cec3   ; a pDecorado
	ld (0bf60h),ix		;cec7   ; a pSalidas
	ld a,007h		;cecb   ; el suelo se pinta en la primera columna
	ld (0d0b1h),a		;cecd   ; a cuentaSuelo
	ld b,040h		;ced0   ; llena las 64 columnas de la ventana
prepara_fase_corre:
	push bc			;ced2
	call corre_decorado		;ced3
	pop bc			;ced6
	djnz prepara_fase_corre		;ced7
	ld hl,0bf62h		;ced9   ; las tres fichas de enemigos, a cero
	ld de,0bf63h		;cedc
	ld bc,0002fh		;cedf   ; 48 bytes
	ld (hl),000h		;cee2
	ldir		;cee4
	ret			;cee6
rotulo_fase:
	ld a,(0cf3ch)		;cee7   ; rotuloFase
	or a			;ceea
	jr nz,rotulo_fase_cuenta		;ceeb   ; hay uno puesto
	ld hl,00040h		;ceed   ; el principio de cada fase mas 64: el decorado ya esta entero
	ld de,(0d0b7h)		;cef0   ; columnaRecorrido
	ld a,001h		;cef4
	call compara_hl_de		;cef6   ; columnaRecorrido con la columna 0x040
	jr z,rotulo_fase_nuevo		;cef9   ; si columnaRecorrido es 64
	inc a			;cefb   ; 0x120 mas alla
	ld hl,00160h		;cefc
	call compara_hl_de		;ceff   ; columnaRecorrido con la columna 0x160
	jr z,rotulo_fase_nuevo		;cf02   ; si columnaRecorrido es 352
	inc a			;cf04   ; y 0x140 mas
	ld hl,002a0h		;cf05
	call compara_hl_de		;cf08   ; columnaRecorrido con la columna 0x2A0
	ret nz			;cf0b   ; si columnaRecorrido no es 672
rotulo_fase_nuevo:
	ld c,a			;cf0c
	ld a,(0cf3dh)		;cf0d   ; el de esta fase ya se ha enseniado
	cp c			;cf10
	ret z			;cf11
	ld a,c			;cf12
	ld (0cf3ch),a		;cf13   ; a rotuloFase
	ld (0cf3dh),a		;cf16   ; a rotuloVisto
	ld (0cf3ch),a		;cf19   ; a rotuloFase
	ld a,024h		;cf1c   ; 36 vueltas
	ld (0cf3eh),a		;cf1e   ; a rotuloCuenta
rotulo_fase_cuenta:
	ld a,(0cf3eh)		;cf21   ; rotuloCuenta
	dec a			;cf24
	ld (0cf3eh),a		;cf25   ; a rotuloCuenta
	jr nz,rotulo_fase_pinta		;cf28   ; si rotuloCuenta - 1 no es 0
	ld (0cf3ch),a		;cf2a   ; a rotuloFase
	ret			;cf2d
rotulo_fase_pinta:
	bit 2,a		;cf2e   ; parpadea: cuatro vueltas si y cuatro no
	ret nz			;cf30
	ld a,(0cf3ch)		;cf31   ; rotuloFase
	add a,03fh		;cf34   ; las figuras 64, 65 y 66
	ld de,02818h		;cf36   ; linea 40, columna 24
	jp dibuja_figura		;cf39

; ----------------------------------------------------------------------
; DATOS rotuloFase: El rotulo que se esta enseniando; 0, ninguno
;   0xcf3c..0xcf3d  (1 bytes)
DATA_rotuloFase:
	defb 000h	; cf3c

; ----------------------------------------------------------------------
; DATOS rotuloVisto: El ultimo que se ha enseniado
;   0xcf3d..0xcf3e  (1 bytes)
DATA_rotuloVisto:
	defb 000h	; cf3d

; ----------------------------------------------------------------------
; DATOS rotuloCuenta: Vueltas que le quedan
;   0xcf3e..0xcf3f  (1 bytes)
DATA_rotuloCuenta:
	defb 000h	; cf3e

; ----------------------------------------------------------------------
; DATOS unRet: Un ret: se pone en vez de la rutina que pinta cuando una figura
;   no se tiene que ver
;   0xcf3f..0xcf40  (1 bytes)
DATA_unRet:
	defb 0c9h	; cf3f

; ======================================================================
; CODIGO 0xcf40..0xcf97  (87 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== GUARDAR Y REPONER LO QUE TAPAN LAS FIGURAS =====
; ----------------------------------------------------------------------
guarda_fondo:
	push bc			;cf40
	push de			;cf41
	push hl			;cf42
	ex de,hl			;cf43
	ld hl,(0cf97h)		;cf44   ; una lista desde 0x61AA: medidas, sitio en la ventana y donde se ha guardado
	ld (hl),c			;cf47   ; ancho
	inc hl			;cf48
	ld (hl),b			;cf49   ; alto
	inc hl			;cf4a
	ld (hl),e			;cf4b   ; columna
	inc hl			;cf4c
	ld (hl),d			;cf4d   ; y linea
	inc hl			;cf4e
	ld de,(0cf99h)		;cf4f   ; pFondoGuardado
	ld (hl),e			;cf53   ; y donde se guarda
	inc hl			;cf54
	ld (hl),d			;cf55
	inc hl			;cf56
	ld (0cf97h),hl		;cf57   ; a pListaFondo
	pop hl			;cf5a
	push hl			;cf5b
	call guarda_rectangulo		;cf5c   ; copia el rectangulo a partir de 0x42B0
	ld (0cf99h),hl		;cf5f   ; a pFondoGuardado
	pop hl			;cf62
	pop de			;cf63
	pop bc			;cf64
	ret			;cf65

; ----------------------------------------------------------------------
; Repone los rectangulos del ultimo al primero
; ----------------------------------------------------------------------
deshace:
	ld hl,(0cf97h)		;cf66   ; pListaFondo
	dec hl			;cf69
	ld d,(hl)			;cf6a   ; donde se guardo
	dec hl			;cf6b
	ld e,(hl)			;cf6c
	ld a,e			;cf6d
	or d			;cf6e   ; un cero: no quedan
	jr z,vacia_lista		;cf6f
	dec hl			;cf71
	push de			;cf72
	ld d,(hl)			;cf73   ; columna y linea
	dec hl			;cf74
	ld e,(hl)			;cf75
	dec hl			;cf76
	ld b,(hl)			;cf77   ; alto y ancho
	dec hl			;cf78
	ld c,(hl)			;cf79
	ld (0cf97h),hl		;cf7a   ; a pListaFondo
	ex de,hl			;cf7d
	pop de			;cf7e
	call repone_rectangulo		;cf7f
	jr deshace		;cf82
vacia_lista:
	ld hl,061aah		;cf84
	ld (0cf97h),hl		;cf87   ; a pListaFondo
	ld hl,00000h		;cf8a   ; un cero delante de la lista
	ld (061a8h),hl		;cf8d   ; a listaFondo
	ld hl,042b0h		;cf90   ; y lo guardado, desde 0x42B0
	ld (0cf99h),hl		;cf93   ; a pFondoGuardado
	ret			;cf96

; ----------------------------------------------------------------------
; DATOS pListaFondo: El final de la lista
;   0xcf97..0xcf99  (2 bytes)
DATA_pListaFondo:
	defb 000h,000h	; cf97

; ----------------------------------------------------------------------
; DATOS pFondoGuardado: Donde se guarda lo siguiente
;   0xcf99..0xcf9b  (2 bytes)
DATA_pFondoGuardado:
	defb 000h,000h	; cf99

; ======================================================================
; CODIGO 0xcf9b..0xd0b1  (278 bytes)
; ======================================================================


prepara_pantalla:
	call cls		;cf9b
	call tabla_medio_byte		;cf9e
	ret			;cfa1
borra_bufer:
	ld hl,04ab0h		;cfa2   ; 104 lineas de 40 bytes
	ld de,04ab1h		;cfa5
	ld bc,0103fh		;cfa8   ; 4.159 bytes
	ld (hl),000h		;cfab
	ldir		;cfad
	ret			;cfaf

; ----------------------------------------------------------------------
; Una columna mas: pinta lo que entra por la derecha y corre el bufer entero cuatro puntos a la izquierda
; ----------------------------------------------------------------------
corre_decorado:
	ld hl,(0d0b7h)		;cfb0   ; columnaRecorrido
	ld de,003c0h		;cfb3   ; el final
	call compara_hl_de		;cfb6   ; columnaRecorrido con la columna 0x3C0
	ret z			;cfb9   ; si columnaRecorrido es 960
	ld a,(0c80eh)		;cfba   ; decoradoParado
	or a			;cfbd   ; hay un gigante
	ret nz			;cfbe   ; si decoradoParado no es 0
	push hl			;cfbf
	call decorado_columna		;cfc0   ; lo que toca en esta columna
	pop hl			;cfc3
	inc hl			;cfc4   ; una mas
	ld (0d0b7h),hl		;cfc5   ; a columnaRecorrido
	ld a,(0d0b6h)		;cfc8   ; columnasPintadas
	cp 040h		;cfcb   ; hasta tener llena la ventana no corre: se va pintando mas a la derecha
	jr z,corre_decorado_ya		;cfcd   ; si columnasPintadas es 64
	inc a			;cfcf
	ld (0d0b6h),a		;cfd0   ; a columnasPintadas
	ret			;cfd3
corre_decorado_ya:
	call corre_bufer		;cfd4
	ret			;cfd7
compara_hl_de:
	push hl			;cfd8   ; HL menos DE, sin cambiar HL
	and a			;cfd9   ; sin acarreo, para restar
	sbc hl,de		;cfda
	pop hl			;cfdc
	ret			;cfdd
decorado_columna:
	ld a,(0d0b1h)		;cfde   ; cada ocho columnas
	cp 007h		;cfe1
	jr nz,decorado_lista		;cfe3   ; si cuentaSuelo no es 7
	xor a			;cfe5
	ld (0665ah),a		;cfe6   ; el suelo, el bloque 0, en su sitio
	ld l,a			;cfe9
	ld h,a			;cfea
	ld (0665ch),hl		;cfeb
	ld a,(0d0b6h)		;cfee   ; columnasPintadas
	or a			;cff1
	jr nz,decorado_suelo		;cff2   ; si columnasPintadas no es 0
	ld a,0f8h		;cff4   ; la primera vez de cada fase, ocho columnas mas a la izquierda y dos veces
	ld (0665ah),a		;cff6
	ld hl,00102h		;cff9
	ld (0665ch),hl		;cffc
decorado_suelo:
	xor a			;cfff
	ld (0d0b1h),a		;d000   ; a cuentaSuelo
	ld c,058h		;d003   ; linea 88
	ld b,008h		;d005   ; ocho columnas mas alla
	jr decorado_bloque		;d007
decorado_lista:
	inc a			;d009
	ld (0d0b1h),a		;d00a   ; a cuentaSuelo

; ----------------------------------------------------------------------
; La lista de la fase: columna, linea, desplazamiento y numero de bloque
; ----------------------------------------------------------------------
decorado_siguiente:
	ld hl,(0d0b2h)		;d00d   ; pDecorado
	ld e,(hl)			;d010   ; en que columna toca
	inc hl			;d011
	ld d,(hl)			;d012
	inc hl			;d013
	ld c,(hl)			;d014   ; la linea
	inc hl			;d015
	ld b,(hl)			;d016   ; lo que se le suma a la columna
	inc hl			;d017
	ld a,(hl)			;d018   ; el numero de bloque
	inc hl			;d019
	push hl			;d01a
	ld hl,(0d0b7h)		;d01b   ; columnaRecorrido
	and a			;d01e   ; sin acarreo, para restar
	sbc hl,de		;d01f
	pop hl			;d021
	ret nz			;d022   ; no le toca todavia
	ld (0d0b2h),hl		;d023   ; a pDecorado
decorado_bloque:
	ld hl,065f4h		;d026   ; bloquesTabla
	add a,a			;d029   ; dos bytes por bloque
	call suma_a_hl		;d02a   ; el dato que toca de bloquesTabla
	ld a,(hl)			;d02d   ; HL = la palabra que hay ahi
	inc hl			;d02e
	ld h,(hl)			;d02f
	ld l,a			;d030
	ld de,02b5ch		;d031   ; su sitio va contado desde 0x2B5C
	add hl,de			;d034   ; el principio del bloque
	ld a,b			;d035
	ld (0d0b5h),a		;d036   ; a bloqueColumna
	ld b,(hl)			;d039   ; cuantas piezas tiene
	inc hl			;d03a
	ld a,c			;d03b
	ld (0d0b4h),a		;d03c   ; a bloqueLinea
decorado_pieza:
	push bc			;d03f
	ld a,(hl)			;d040
	cp 009h		;d041
	jr c,decorado_pieza_2		;d043
	sub 004h		;d045   ; de la 9 en adelante, cuatro menos: los numeros 5 a 8 no se usan
decorado_pieza_2:
	inc hl			;d047
	ld e,(hl)			;d048   ; columna
	inc hl			;d049
	ld d,(hl)			;d04a   ; linea
	inc hl			;d04b
	ld c,(hl)			;d04c   ; veces en horizontal
	inc hl			;d04d
	ld b,(hl)			;d04e
	inc hl			;d04f   ; y en vertical
	push hl			;d050
	push af			;d051
	ld a,(0d0b6h)		;d052   ; columnasPintadas
	add a,e			;d055   ; la que entra mas la suya
	ld l,a			;d056
	ld a,(0d0b5h)		;d057   ; bloqueColumna
	add a,l			;d05a
	ld l,a			;d05b
	ld a,(0d0b4h)		;d05c   ; bloqueLinea
	add a,d			;d05f   ; y la linea
	ld h,a			;d060
	ld a,c			;d061
	or b			;d062
	jr z,decorado_pieza_sola		;d063   ; una sola vez
	pop af			;d065
	call medidas_pieza		;d066   ; lo que avanza por cada repeticion: su ancho y su alto
decorado_repite_v:
	push bc			;d069
	push hl			;d06a
decorado_repite_h:
	push af			;d06b
	push bc			;d06c
	push de			;d06d
	push hl			;d06e
	call pieza_recortada		;d06f
	call pinta_pieza		;d072
	pop hl			;d075
	pop de			;d076
	pop bc			;d077
	ld a,l			;d078
	add a,e			;d079
	ld l,a			;d07a   ; a la derecha, su ancho
	pop af			;d07b
	dec c			;d07c
	jr nz,decorado_repite_h		;d07d
	pop hl			;d07f
	push af			;d080
	ld a,h			;d081
	add a,d			;d082
	ld h,a			;d083
	pop af			;d084   ; y hacia abajo, su alto
	pop bc			;d085
	djnz decorado_repite_v		;d086
decorado_pieza_sig:
	pop hl			;d088
	pop bc			;d089
	djnz decorado_pieza		;d08a
	jp decorado_siguiente		;d08c
decorado_pieza_sola:
	pop af			;d08f
	call pieza_recortada		;d090
	call pinta_pieza		;d093
	jr decorado_pieza_sig		;d096
medidas_pieza:
	push af			;d098   ; D, el alto en lineas; E, el ancho en columnas
	push hl			;d099
	res 7,a		;d09a
	add a,a			;d09c
	ld hl,0684ch		;d09d   ; piezasTabla
	call suma_a_hl		;d0a0   ; el dato que toca de piezasTabla
	ld a,(hl)			;d0a3   ; HL = la palabra que hay ahi
	inc hl			;d0a4
	ld h,(hl)			;d0a5
	ld l,a			;d0a6
	ld d,(hl)			;d0a7   ; el alto
	inc hl			;d0a8
	ld a,(hl)			;d0a9
	and 00fh		;d0aa
	add a,a			;d0ac   ; dos columnas por caracter
	ld e,a			;d0ad
	pop hl			;d0ae
	pop af			;d0af
	ret			;d0b0

; ----------------------------------------------------------------------
; DATOS cuentaSuelo: De 0 a 7: cada ocho columnas se pinta el suelo
;   0xd0b1..0xd0b2  (1 bytes)
DATA_cuentaSuelo:
	defb 000h	; d0b1

; ----------------------------------------------------------------------
; DATOS pDecorado: Por donde va la lista de la fase
;   0xd0b2..0xd0b4  (2 bytes)
DATA_pDecorado:
	defb 000h,000h	; d0b2

; ----------------------------------------------------------------------
; DATOS bloqueLinea: Linea donde se pinta el bloque
;   0xd0b4..0xd0b5  (1 bytes)
DATA_bloqueLinea:
	defb 000h	; d0b4

; ----------------------------------------------------------------------
; DATOS bloqueColumna: Lo que se suma a su columna
;   0xd0b5..0xd0b6  (1 bytes)
DATA_bloqueColumna:
	defb 000h	; d0b5

; ----------------------------------------------------------------------
; DATOS columnasPintadas: Cuantas hay en el bufer, hasta 64
;   0xd0b6..0xd0b7  (1 bytes)
DATA_columnasPintadas:
	defb 000h	; d0b6

; ----------------------------------------------------------------------
; DATOS columnaRecorrido: La columna del recorrido que entra por la derecha
;   0xd0b7..0xd0b9  (2 bytes)
DATA_columnaRecorrido:
	defb 000h,000h	; d0b7

; ======================================================================
; CODIGO 0xd0b9..0xd154  (155 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; Medidas de la pieza A, recortadas a las 104 lineas. Devuelve B, el alto; C, el ancho; DE, sus bytes; y A = 0 si no se ve
; ----------------------------------------------------------------------
pieza_recortada:
	push hl			;d0b9
	call pieza		;d0ba
	pop hl			;d0bd
	ld a,h			;d0be
	cp 068h		;d0bf
	jr nc,pieza_por_arriba		;d0c1   ; empieza dentro
	add a,b			;d0c3
	cp 068h		;d0c4
	ret c			;d0c6   ; y acaba dentro
	ld a,068h		;d0c7   ; hasta el borde de abajo
	sub h			;d0c9
	ld b,a			;d0ca
	ret			;d0cb
pieza_por_arriba:
	add a,b			;d0cc
	bit 7,a		;d0cd   ; linea mas alto: lo que asoma por arriba
	jr z,pieza_salta_lineas		;d0cf
	xor a			;d0d1   ; nada
	ret			;d0d2
pieza_salta_lineas:
	ld b,a			;d0d3
	ld a,h			;d0d4   ; las lineas que hay que saltar
	neg		;d0d5
	push bc			;d0d7
	push hl			;d0d8
	bit 4,c		;d0d9   ; con mascara, el doble de bytes por linea
	jr z,pieza_salta_lineas_2		;d0db
	res 4,c		;d0dd
	sla c		;d0df   ; dos bytes por caracter: dibujo y mascara
pieza_salta_lineas_2:
	call multiplica_byte		;d0e1   ; lineas por ancho
	ld l,a			;d0e4
	ld h,000h		;d0e5
	add hl,de			;d0e7
	ex de,hl			;d0e8
	pop hl			;d0e9
	pop bc			;d0ea
	ld h,000h		;d0eb   ; empieza en la linea 0
	ld a,b			;d0ed
	ret			;d0ee
pieza:
	push af			;d0ef
	add a,a			;d0f0   ; dos bytes por pieza
	ld hl,0684ch		;d0f1   ; piezasTabla
	jr nc,pieza_2		;d0f4
	inc h			;d0f6
pieza_2:
	call suma_a_hl		;d0f7
	ld a,(hl)			;d0fa   ; HL = la palabra que hay ahi
	inc hl			;d0fb
	ld h,(hl)			;d0fc
	ld l,a			;d0fd
	ld b,(hl)			;d0fe   ; alto en lineas
	inc hl			;d0ff
	ld c,(hl)			;d100   ; ancho en caracteres; el bit 4 dice que lleva mascara
	ld e,l			;d101   ; DE, el primer byte: detras del alto y el ancho
	ld d,h			;d102
	inc de			;d103
	pop af			;d104
	ret			;d105
suma_a_hl:
	add a,l			;d106
	ld l,a			;d107
	ret nc			;d108
	inc h			;d109
	ret			;d10a

; ----------------------------------------------------------------------
; H, la linea; L, la columna. Devuelve HL = 0x4AB0 + linea x 40 + columna / 2
; ----------------------------------------------------------------------
sitio_en_bufer:
	push de			;d10b
	ld a,l			;d10c
	srl a		;d10d   ; dos columnas por byte
	ld l,h			;d10f
	ld h,000h		;d110
	add hl,hl			;d112
	add hl,hl			;d113   ; x 8
	add hl,hl			;d114
	push hl			;d115   ; x 8
	add hl,hl			;d116
	add hl,hl			;d117   ; y x 32
	pop de			;d118
	add hl,de			;d119
	call suma_a_hl		;d11a
	ld de,04ab0h		;d11d   ; el bufer de la ventana
	add hl,de			;d120   ; mas el principio del bufer
	pop de			;d121
	ret			;d122
guarda_rectangulo:
	ld a,0ebh		;d123   ; 0xEB, ex de,hl: del bufer al almacen
	jr copia_rectangulo		;d125
repone_rectangulo:
	xor a			;d127   ; un nop: del almacen al bufer
copia_rectangulo:
	ld (copia_rectangulo_linea),a		;d128   ; la primera instruccion de cada linea
	ld (0d16ah),a		;d12b
	res 4,c		;d12e
	bit 0,l		;d130   ; en columna impar ocupa un caracter mas
	jr z,copia_rectangulo_2		;d132
	inc c			;d134
copia_rectangulo_2:
	call sitio_en_bufer		;d135
	ld a,c			;d138
	neg		;d139
	add a,028h		;d13b
	ld (0d169h),a		;d13d   ; el paso a la linea siguiente
	sub 01eh		;d140   ; 40 menos el ancho, menos 30: los ldi que se saltan
	exx			;d142
	add a,a			;d143
	ld hl,0d154h		;d144   ; entra en la fila de diez ldi segun el ancho
	call suma_a_hl		;d147   ; el dato que toca de copiaLinea
	ld (0d152h),hl		;d14a   ; escribe dentro de la instruccion de 0xD151
	exx			;d14d
	ex de,hl			;d14e
	ld c,d			;d14f
copia_rectangulo_linea:
	nop			;d150   ; la escribe 0xD128
	jp 00000h		;d151   ; BIOS CHKRAM - Tests RAM and sets RAM slot for the system  [alias: STARTUP, RESET, BOOT] | la direccion, 0xD14A

; ----------------------------------------------------------------------
; DATOS copiaLinea: Diez ldi seguidos, sumar el paso, djnz y ret: se entra por
;   el que toca segun el ancho. Es codigo; se llega con el salto de 0xD151
;   0xd154..0xd173  (31 bytes)
DATA_copiaLinea:
	defb 0edh,0a0h,0edh,0a0h,0edh,0a0h,0edh,0a0h,0edh,0a0h,0edh,0a0h,0edh,0a0h,0edh,0a0h,0edh,0a0h,0edh,0a0h	; d154  ....................
	defb 03eh,000h,000h,083h,05fh,030h,001h,014h,010h,0ddh,0c9h	; d168  >..._0.....

; ======================================================================
; CODIGO 0xd173..0xd22c  (185 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; Una pieza del decorado, sin mascara: tapa lo que hay
; ----------------------------------------------------------------------
pinta_pieza:
	bit 0,l		;d173
	jr z,$-78		;d175   ; en columna par, copia bytes enteros
	ld a,028h		;d177
	sub c			;d179
	ld (0d19dh),a		;d17a   ; escribe dentro de la instruccion de 0xD19C
	call sitio_en_bufer		;d17d
pinta_pieza_medio:
	push bc			;d180   ; en columna impar, corrida cuatro puntos
	ld a,c			;d181
	ld c,(hl)			;d182
pinta_pieza_medio_byte:
	push af			;d183
	ld a,(de)			;d184
	rrca			;d185   ; medio byte
	rrca			;d186
	rrca			;d187
	rrca			;d188
	ld b,a			;d189
	xor c			;d18a   ; junta la mitad de antes con la de ahora
	and 00fh		;d18b
	xor c			;d18d
	ld (hl),a			;d18e
	inc hl			;d18f
	inc de			;d190
	ld c,b			;d191   ; lo que queda para el byte siguiente
	pop af			;d192
	dec a			;d193
	jr nz,pinta_pieza_medio_byte		;d194
	ld a,c			;d196   ; el ultimo medio byte
	xor (hl)			;d197
	and 0f0h		;d198
	xor (hl)			;d19a
	ld (hl),a			;d19b
	ld a,000h		;d19c   ; a la linea siguiente; lo escribe 0xD17A
	add a,l			;d19e
	ld l,a			;d19f
	jr nc,pinta_pieza_medio_sig		;d1a0
	inc h			;d1a2
pinta_pieza_medio_sig:
	pop bc			;d1a3
	djnz pinta_pieza_medio		;d1a4
	ret			;d1a6

; ----------------------------------------------------------------------
; Las 104 lineas, cuatro puntos a la izquierda: cuarenta rld por linea, desde el final
; ----------------------------------------------------------------------
corre_bufer:
	ld hl,05aefh		;d1a7
	ld a,l			;d1aa
	ld (0d22ch),a		;d1ab   ; marca que ha corrido: el bucle no tiene que esperar
	ld b,068h		;d1ae
corre_bufer_linea:
	xor a			;d1b0   ; por la derecha entran ceros
	rld		;d1b1   ; cada rld mete medio byte por la derecha y saca otro por la izquierda, que pasa al byte de al lado
	dec hl			;d1b3
	rld		;d1b4
	dec hl			;d1b6
	rld		;d1b7
	dec hl			;d1b9
	rld		;d1ba
	dec hl			;d1bc
	rld		;d1bd
	dec hl			;d1bf
	rld		;d1c0
	dec hl			;d1c2
	rld		;d1c3
	dec hl			;d1c5
	rld		;d1c6
	dec hl			;d1c8
	rld		;d1c9
	dec hl			;d1cb
	rld		;d1cc
	dec hl			;d1ce
	rld		;d1cf
	dec hl			;d1d1
	rld		;d1d2
	dec hl			;d1d4
	rld		;d1d5
	dec hl			;d1d7
	rld		;d1d8
	dec hl			;d1da
	rld		;d1db
	dec hl			;d1dd
	rld		;d1de
	dec hl			;d1e0
	rld		;d1e1
	dec hl			;d1e3
	rld		;d1e4
	dec hl			;d1e6
	rld		;d1e7
	dec hl			;d1e9
	rld		;d1ea
	dec hl			;d1ec
	rld		;d1ed
	dec hl			;d1ef
	rld		;d1f0
	dec hl			;d1f2
	rld		;d1f3
	dec hl			;d1f5
	rld		;d1f6
	dec hl			;d1f8
	rld		;d1f9
	dec hl			;d1fb
	rld		;d1fc
	dec hl			;d1fe
	rld		;d1ff
	dec hl			;d201
	rld		;d202
	dec hl			;d204
	rld		;d205
	dec hl			;d207
	rld		;d208
	dec hl			;d20a
	rld		;d20b
	dec hl			;d20d
	rld		;d20e
	dec hl			;d210
	rld		;d211
	dec hl			;d213
	rld		;d214
	dec hl			;d216
	rld		;d217
	dec hl			;d219
	rld		;d21a
	dec hl			;d21c
	rld		;d21d
	dec hl			;d21f
	rld		;d220
	dec hl			;d222
	rld		;d223
	dec hl			;d225
	rld		;d226
	dec hl			;d228
	djnz corre_bufer_linea		;d229   ; 104 veces
	ret			;d22b

; ----------------------------------------------------------------------
; DATOS haCorrido: Distinto de cero: el decorado ha corrido en esta vuelta
;   0xd22c..0xd22d  (1 bytes)
DATA_haCorrido:
	defb 000h	; d22c

; ======================================================================
; CODIGO 0xd22d..0xd236  (9 bytes)
; ======================================================================


espera_fija:
	ld bc,00fa0h		;d22d   ; 4.000 vueltas
espera_fija_bucle:
	dec bc			;d230
	ld a,b			;d231
	or c			;d232
	jr nz,espera_fija_bucle		;d233
	ret			;d235

; ----------------------------------------------------------------------
; DATOS pVolcado: Por donde va el volcado
;   0xd236..0xd238  (2 bytes)
DATA_pVolcado:
	defb 0b0h,04ah	; d236

; ======================================================================
; CODIGO 0xd238..0xd2c5  (141 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; El bufer a la pantalla: trece filas de 32 caracteres. Los colores no se tocan: en la ventana son siempre gris sobre negro
; ----------------------------------------------------------------------
vuelca:
	ld hl,(0d3d7h)		;d238   ; pBufPatrones
	ld (0d236h),hl		;d23b   ; a pVolcado
	ld hl,00000h		;d23e
	ld a,00dh		;d241   ; trece filas
	ld de,00028h		;d243   ; 40 bytes de una linea a la de abajo
vuelca_fila:
	push af			;d246
	push hl			;d247
	ld a,l			;d248
	di			;d249
	call vuelca_caracteres		;d24a
	ld hl,(0d236h)		;d24d   ; pVolcado
	ld bc,00140h		;d250   ; ocho lineas mas abajo
	add hl,bc			;d253
	ld (0d236h),hl		;d254   ; a pVolcado
	pop hl			;d257
	inc h			;d258   ; 256 bytes de VRAM mas alla
	pop af			;d259
	dec a			;d25a
	jr nz,vuelca_fila		;d25b
	ei			;d25d
	ret			;d25e
vuelca_caracteres:
	out (099h),a		;d25f   ; direccion de escritura
	ld a,h			;d261
	or 040h		;d262
	out (099h),a		;d264   ; y el byte alto, o el numero de registro
	ld hl,(0d236h)		;d266   ; pVolcado
	ld b,020h		;d269   ; 32 caracteres
vuelca_caracter:
	push hl			;d26b
	ld a,(hl)			;d26c   ; ocho lineas
	out (098h),a		;d26d   ; a la VRAM
	add hl,de			;d26f
	ld a,(hl)			;d270
	out (098h),a		;d271   ; a la VRAM
	add hl,de			;d273
	ld a,(hl)			;d274
	out (098h),a		;d275   ; a la VRAM
	add hl,de			;d277
	ld a,(hl)			;d278
	out (098h),a		;d279   ; a la VRAM
	add hl,de			;d27b
	ld a,(hl)			;d27c
	out (098h),a		;d27d   ; a la VRAM
	add hl,de			;d27f
	ld a,(hl)			;d280
	out (098h),a		;d281   ; a la VRAM
	add hl,de			;d283
	ld a,(hl)			;d284
	out (098h),a		;d285   ; a la VRAM
	add hl,de			;d287
	ld a,(hl)			;d288
	out (098h),a		;d289   ; a la VRAM
	pop hl			;d28b
	inc hl			;d28c
	djnz vuelca_caracter		;d28d   ; 32 veces
	ret			;d28f

; ----------------------------------------------------------------------
; Una pieza con mascara. Lee los bytes con la pila: E, el dibujo; D, la mascara
; ----------------------------------------------------------------------
pinta_pieza_mascara:
	di			;d290   ; por eso no puede entrar la interrupcion
	ld (0d2c5h),sp		;d291   ; a pilaGuardada
	res 4,c		;d295
	bit 0,l		;d297
	jr nz,$+46		;d299   ; en columna impar, por 0xD2C7
	ld a,028h		;d29b
	sub c			;d29d
	ld (0d2b7h),a		;d29e   ; escribe dentro de la instruccion de 0xD2B6
	ld a,c			;d2a1
	ld (0d2b5h),a		;d2a2   ; el ancho, dentro del bucle
	call sitio_en_bufer		;d2a5
	ex de,hl			;d2a8
	ld sp,hl			;d2a9
	ex de,hl			;d2aa
pinta_mascara_byte:
	pop de			;d2ab
	ld a,(hl)			;d2ac
	and d			;d2ad   ; deja lo que la mascara permite
	or e			;d2ae   ; y encima el dibujo
	ld (hl),a			;d2af
	inc hl			;d2b0
	dec c			;d2b1
	jr nz,pinta_mascara_byte		;d2b2
	ld c,000h		;d2b4   ; el ancho lo escribe 0xD2A2
	ld a,000h		;d2b6   ; y el paso, 0xD29E
	add a,l			;d2b8
	ld l,a			;d2b9
	jr nc,pinta_mascara_sig		;d2ba
	inc h			;d2bc
pinta_mascara_sig:
	djnz pinta_mascara_byte		;d2bd
pinta_mascara_fin:
	ld sp,(0d2c5h)		;d2bf   ; pilaGuardada
	ei			;d2c3
	ret			;d2c4

; ----------------------------------------------------------------------
; DATOS pilaGuardada: La pila del programa mientras se pinta
;   0xd2c5..0xd2c7  (2 bytes)
DATA_pilaGuardada:
	defb 000h,000h	; d2c5

; ======================================================================
; CODIGO 0xd2c7..0xd33c  (117 bytes)
; ======================================================================


pinta_mascara_medio:
	ld ix,06300h		;d2c7   ; la tabla que da la vuelta a los dos medios bytes
	ld a,028h		;d2cb
	sub c			;d2cd
	ld (0d305h),a		;d2ce   ; escribe dentro de la instruccion de 0xD304
	ld a,c			;d2d1
	ld (0d302h),a		;d2d2   ; escribe dentro de la instruccion de 0xD301
	call sitio_en_bufer		;d2d5
	ex de,hl			;d2d8
	ld sp,hl			;d2d9
	ex de,hl			;d2da
	ex af,af'			;d2db
	ld a,c			;d2dc
pinta_mascara_medio_linea:
	ld c,(hl)			;d2dd
pinta_mascara_medio_byte:
	ex af,af'			;d2de
	pop de			;d2df   ; E, el dibujo; D, la mascara. Cada uno pasa por IXL, el byte bajo de IX
	defb 0ddh,06bh	;ld ixl,e		;d2e0
	ld e,(ix+000h)		;d2e2   ; el dibujo, con las mitades cambiadas
	defb 0ddh,06ah	;ld ixl,d		;d2e5
	ld d,(ix+000h)		;d2e7   ; y la mascara
	ld a,c			;d2ea
	and d			;d2eb
	or e			;d2ec
	xor c			;d2ed   ; cambia solo el medio byte de la derecha
	and 00fh		;d2ee
	xor c			;d2f0
	ld (hl),a			;d2f1
	inc hl			;d2f2
	ld a,(hl)			;d2f3
	ld c,a			;d2f4
	and d			;d2f5
	or e			;d2f6
	xor c			;d2f7
	and 0f0h		;d2f8   ; y en el siguiente, el de la izquierda
	xor c			;d2fa
	ld (hl),a			;d2fb
	ld c,a			;d2fc
	ex af,af'			;d2fd
	dec a			;d2fe
	jr nz,pinta_mascara_medio_byte		;d2ff
	ld a,000h		;d301
	ex af,af'			;d303
	ld a,000h		;d304
	add a,l			;d306
	ld l,a			;d307
	jr nc,pinta_mascara_medio_sig		;d308
	inc h			;d30a
pinta_mascara_medio_sig:
	ex af,af'			;d30b
	djnz pinta_mascara_medio_linea		;d30c
	jr $-79		;d30e   ; a pinta_mascara_fin
tabla_medio_byte:
	ld hl,06300h		;d310   ; en 0x6300, cada byte con sus dos mitades cambiadas
tabla_medio_byte_uno:
	ld a,l			;d313
	rrca			;d314   ; cuatro giros: las dos mitades, cambiadas
	rrca			;d315
	rrca			;d316
	rrca			;d317
	ld (hl),a			;d318
	inc l			;d319
	jr nz,tabla_medio_byte_uno		;d31a
	ret			;d31c

; ----------------------------------------------------------------------
; ===== LOS SONIDOS =====
; No hay musica. La interrupcion lleva dos voces, A y B; cada una lee su lista: registro y valor para el PSG, y lo que hay que esperar.
; ----------------------------------------------------------------------
prepara_sonidos:
	ld hl,0d34bh		;d31d   ; la voz A, callada
	ld (0d33ch),hl		;d320   ; a pVozA
	ld hl,0d343h		;d323   ; la B, a poner a cero los tres volumenes
	ld (0d33eh),hl		;d326   ; a pVozB
	xor a			;d329
	ld (0d341h),a		;d32a   ; a esperaVozA
	ld (0d342h),a		;d32d   ; a esperaVozB
	ld a,03fh		;d330   ; el mezclador
	ld (0d340h),a		;d332   ; a mezclador
	ld hl,0d34dh		;d335   ; la rutina que llama la interrupcion
	ld (0d6edh),hl		;d338   ; escribe dentro de la instruccion de 0xD6EC
	ret			;d33b

; ----------------------------------------------------------------------
; DATOS pVozA: Por donde va la voz A
;   0xd33c..0xd33e  (2 bytes)
DATA_pVozA:
	defb 000h,000h	; d33c

; ----------------------------------------------------------------------
; DATOS pVozB: Por donde va la B
;   0xd33e..0xd340  (2 bytes)
DATA_pVozB:
	defb 000h,000h	; d33e

; ----------------------------------------------------------------------
; DATOS mezclador: El registro 7 del PSG
;   0xd340..0xd341  (1 bytes)
DATA_mezclador:
	defb 000h	; d340

; ----------------------------------------------------------------------
; DATOS esperaVozA: Cuadros que faltan para seguir con ella
;   0xd341..0xd342  (1 bytes)
DATA_esperaVozA:
	defb 000h	; d341

; ----------------------------------------------------------------------
; DATOS esperaVozB: Lo mismo con la B
;   0xd342..0xd343  (1 bytes)
DATA_esperaVozB:
	defb 000h	; d342

; ----------------------------------------------------------------------
; DATOS sonidoSilencio: Los tres volumenes a cero y el mezclador cerrado. Los
;   dos 0xFF son el sonido acabado
;   0xd343..0xd34d  (10 bytes)
DATA_sonidoSilencio:
	defb 008h,000h,009h,000h,00ah,000h,007h,03fh,0ffh,0ffh	; d343  .......?..

; ======================================================================
; CODIGO 0xd34d..0xd3d2  (133 bytes)
; ======================================================================


sonidos_cuadro:
	ld hl,(0d33ch)		;d34d   ; la voz A
	ld a,(0d341h)		;d350   ; esperaVozA
	or a			;d353
	jr z,voz_a		;d354   ; si esperaVozA es 0
	dec a			;d356
	ld (0d341h),a		;d357   ; a esperaVozA
	jr voz_b		;d35a
voz_a:
	ld a,(hl)			;d35c
	inc a			;d35d   ; 0xFF: acabada
	jr z,voz_b		;d35e
	call registros_psg		;d360
	inc a			;d363   ; un 0xFF detras de los registros acaba
	jr z,voz_b		;d364
	dec a			;d366
	rla			;d367   ; bit 7: el byte siguiente son los cuadros de espera
	jr nc,voz_a_pausa		;d368
	ld a,(hl)			;d36a
	inc hl			;d36b
	ld (0d341h),a		;d36c   ; a esperaVozA
	jr voz_b		;d36f
voz_a_pausa:
	rla			;d371   ; bit 6: una espera aqui mismo, sin salir. Ningun sonido la usa
	jr nc,voz_b		;d372
	ld e,(hl)			;d374
	inc hl			;d375
	ld d,(hl)			;d376
	inc hl			;d377
voz_a_pausa_bucle:
	dec de			;d378
	ld a,e			;d379
	or d			;d37a
	jr nz,voz_a_pausa_bucle		;d37b
voz_b:
	ld (0d33ch),hl		;d37d   ; a pVozA
	ld hl,(0d33eh)		;d380   ; y la voz B, igual
	ld a,(0d342h)		;d383   ; esperaVozB
	or a			;d386
	jr z,voz_b_lee		;d387   ; si esperaVozB es 0
	dec a			;d389
	ld (0d342h),a		;d38a   ; a esperaVozB
	jr voz_b_fin		;d38d
voz_b_lee:
	ld a,(hl)			;d38f
	inc a			;d390   ; 0xFF: acabada
	jr z,voz_b_fin		;d391
	call registros_psg		;d393
	inc a			;d396
	jr z,voz_b_fin		;d397
	dec a			;d399
	rla			;d39a
	jr nc,voz_b_pausa		;d39b
	ld a,(hl)			;d39d
	inc hl			;d39e
	ld (0d342h),a		;d39f   ; a esperaVozB
	jr voz_b_fin		;d3a2
voz_b_pausa:
	rla			;d3a4
	jr nc,voz_b_fin		;d3a5
	ld e,(hl)			;d3a7
	inc hl			;d3a8
	ld d,(hl)			;d3a9
	inc hl			;d3aa
voz_b_pausa_bucle:
	dec de			;d3ab
	ld a,e			;d3ac
	or d			;d3ad
	jr nz,voz_b_pausa_bucle		;d3ae
voz_b_fin:
	ld (0d33eh),hl		;d3b0   ; a pVozB
	ret			;d3b3

; ----------------------------------------------------------------------
; Los pares de registro y valor, hasta un numero de 16 en adelante
; ----------------------------------------------------------------------
registros_psg:
	ld a,(hl)			;d3b4
	inc hl			;d3b5
	cp 010h		;d3b6
	ret nc			;d3b8
	cp 00fh		;d3b9   ; el 15 es el mezclador: lo que se conserva y lo que se pone
	ld c,(hl)			;d3bb
	inc hl			;d3bc
	jr nz,registro_psg		;d3bd
	ld b,(hl)			;d3bf
	inc hl			;d3c0
	ld a,(0d340h)		;d3c1   ; mezclador
	and c			;d3c4
	or b			;d3c5
	ld (0d340h),a		;d3c6   ; a mezclador
	ld c,a			;d3c9
	ld a,007h		;d3ca
registro_psg:
	ld e,c			;d3cc
	call 00093h		;d3cd   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	jr registros_psg		;d3d0

; ----------------------------------------------------------------------
; DATOS modoNumero: Los ceros de delante de los numeros: 0, no salen; 1,
;   salen; 2, espacios
;   0xd3d2..0xd3d3  (1 bytes)
DATA_modoNumero:
	defb 000h	; d3d2

; ----------------------------------------------------------------------
; DATOS modoHexa: Con algo distinto de 0, en hexadecimal
;   0xd3d3..0xd3d4  (1 bytes)
DATA_modoHexa:
	defb 000h	; d3d3

; ----------------------------------------------------------------------
; DATOS anchoTab: Columnas del tabulador
;   0xd3d4..0xd3d5  (1 bytes)
DATA_anchoTab:
	defb 008h	; d3d4

; ----------------------------------------------------------------------
; DATOS aPantalla: 0: las letras y las piezas van a la pantalla; 1: al bufer
;   0xd3d5..0xd3d6  (1 bytes)
DATA_aPantalla:
	defb 000h	; d3d5

; ----------------------------------------------------------------------
; DATOS anchoBufer: Columnas del bufer o de la pantalla
;   0xd3d6..0xd3d7  (1 bytes)
DATA_anchoBufer:
	defb 020h	; d3d6

; ----------------------------------------------------------------------
; DATOS pBufPatrones: El bufer de la ventana, 0x4AB0
;   0xd3d7..0xd3d9  (2 bytes)
DATA_pBufPatrones:
	defb 0b0h,04ah	; d3d7

; ----------------------------------------------------------------------
; DATOS pBufColores: Bufer de colores. No hay
;   0xd3d9..0xd3db  (2 bytes)
DATA_pBufColores:
	defb 000h,000h	; d3d9

; ----------------------------------------------------------------------
; DATOS pColorAqui: El color de la ultima direccion calculada
;   0xd3db..0xd3dd  (2 bytes)
DATA_pColorAqui:
	defb 000h,000h	; d3db

; ----------------------------------------------------------------------
; DATOS colorLetras: Color de las letras, uno por linea: azul claro las tres
;   primeras; las demas alternan gris y rosa sobre negro
;   0xd3dd..0xd3e5  (8 bytes)
DATA_colorLetras:
	defb 041h,041h,041h,0e1h,081h,0e1h,081h,0e1h	; d3dd  AAA.....

; ----------------------------------------------------------------------
; DATOS registrosVDP: Los ocho registros del VDP: SCREEN 2, sprites de 8 x 8
;   0xd3e5..0xd3ed  (8 bytes)
DATA_registrosVDP:
	defb 002h,0e0h,006h,0ffh,003h,036h,007h,001h	; d3e5  .....6..

; ----------------------------------------------------------------------
; DATOS pLetras: Donde empieza la letra: 0x59F0
;   0xd3ed..0xd3ef  (2 bytes)
DATA_pLetras:
	defb 0f0h,059h	; d3ed

; ----------------------------------------------------------------------
; DATOS pCodigos: La tabla de teclas a letras
;   0xd3ef..0xd3f1  (2 bytes)
DATA_pCodigos:
	defb 0f1h,0d3h	; d3ef

; ----------------------------------------------------------------------
; DATOS codigosTeclas: Que letra da cada tecla, por fila y bit
;   0xd3f1..0xd439  (72 bytes)
DATA_codigosTeclas:
	defb 030h,031h,032h,033h,034h,035h,036h,037h	; d3f1  01234567
	defb 038h,039h,02dh,03dh,05ch,028h,029h,03ah	; d3f9  89-=\():
	defb 02ch,03bh,02ch,026h,02fh,040h,041h,042h	; d401  ,;,&/@AB
	defb 043h,044h,045h,046h,047h,048h,049h,04ah	; d409  CDEFGHIJ
	defb 04bh,04ch,04dh,04eh,04fh,050h,051h,052h	; d411  KLMNOPQR
	defb 053h,054h,055h,056h,057h,058h,059h,05ah	; d419  STUVWXYZ
	defb 001h,002h,003h,004h,006h,031h,032h,033h	; d421  .....123
	defb 034h,035h,008h,009h,00ah,010h,00bh,00dh	; d429  45......
	defb 020h,014h,015h,016h,010h,002h,001h,009h	; d431   .......

; ----------------------------------------------------------------------
; DATOS bitsPalanca: Que bit se apaga por cada direccion de la palanca
;   0xd439..0xd442  (9 bytes)
DATA_bitsPalanca:
	defb 0ffh,0dfh,05fh,07fh,03fh,0bfh,0afh,0efh,0cfh	; d439  .._.?....

; ----------------------------------------------------------------------
; DATOS ranuraROM: Ranura de la ROM, ranura de la RAM, contadores de la
;   busqueda y la pila de antes
;   0xd442..0xd44a  (8 bytes)
DATA_ranuraROM:
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; d442  ........

; ----------------------------------------------------------------------
; DATOS firmaRAM: Los siete bytes DiNaMiC, con los que se prueba si hay RAM en
;   la pagina 1; detras, el mensaje Insuficiente Ram+
;   0xd44a..0xd462  (24 bytes)
DATA_firmaRAM:
	defb 044h,069h,04eh,061h,04dh,069h,043h,049h,06eh,073h,075h,066h,069h,063h,069h,065h	; d44a  DiNaMiCInsuficie
	defb 06eh,074h,065h,020h,052h,061h,06dh,02bh	; d45a  nte Ram+

; ======================================================================
; CODIGO 0xd462..0xdc0e  (1964 bytes)
; ======================================================================


borra_pieza:
	ld a,(0d3d5h)		;d462   ; a la pantalla o al bufer?
	or a			;d465
	jp nz,llena_pieza_bufer		;d466   ; si aPantalla no es 0
	ld hl,0003eh		;d469   ; 0x3E, ld a,n: con el 0 que va detras, ceros
	jr borra_pieza_vram		;d46c
pinta_pieza_lib:
	ld a,(0d3d5h)		;d46e   ; a la pantalla o al bufer?
	or a			;d471
	jp nz,pinta_pieza_bufer		;d472   ; si aPantalla no es 0
	ld hl,0007eh		;d475   ; ld a,(hl): byte a byte

; ----------------------------------------------------------------------
; A la pantalla: por caracteres, y luego los colores con el mismo bucle cambiando su primera instruccion
; ----------------------------------------------------------------------
borra_pieza_vram:
	ld (pinta_pieza_byte),hl		;d478   ; la instruccion de 0xD4D4
	ld a,(0f976h)		;d47b   ; columna x 8
	rlca			;d47e
	rlca			;d47f
	rlca			;d480   ; x 8
	ld l,a			;d481
	ld a,(0f975h)		;d482   ; linea / 8 es el byte alto
	srl a		;d485
	srl a		;d487
	srl a		;d489   ; linea / 8
	or 040h		;d48b   ; bit 6: escribir
	ld h,a			;d48d
	ld de,(0f97fh)		;d48e   ; ancho x 8, para el paso
	ld a,e			;d492
	cp 020h		;d493   ; ancho 32: la fila entera
	jr nz,borra_pieza_paso		;d495
	ld a,001h		;d497   ; el paso de una fila a otra, 256
	ld (0d4e5h),a		;d499   ; escribe dentro de la instruccion de 0xD4E3
	xor a			;d49c
borra_pieza_paso:
	rlca			;d49d
	rlca			;d49e
	rlca			;d49f   ; x 8
	ld (0d4e4h),a		;d4a0   ; escribe dentro de la instruccion de 0xD4E3
	push hl			;d4a3
	call pinta_pieza_filas		;d4a4   ; los patrones
	ld a,(0d3ddh)		;d4a7   ; y ahora los colores: ld a,color
	ld h,a			;d4aa
	ld l,03eh		;d4ab
	ld (pinta_pieza_byte),hl		;d4ad   ; escribe dentro de la instruccion de 0xD4D4
	pop hl			;d4b0   ; la misma direccion
	ld a,h			;d4b1
	or 020h		;d4b2   ; 0x2000 mas arriba
	ld h,a			;d4b4
pinta_pieza_filas:
	ld a,(0f97dh)		;d4b5   ; lineas / 8
	srl a		;d4b8
	srl a		;d4ba
	srl a		;d4bc
	ld b,a			;d4be
pinta_pieza_fila:
	push bc			;d4bf
	push hl			;d4c0
	ld a,l			;d4c1   ; direccion de la VRAM
	di			;d4c2   ; que no entre la interrupcion a medias
	out (099h),a		;d4c3   ; al VDP: el byte bajo de la direccion, o el valor
	ld a,h			;d4c5
	out (099h),a		;d4c6   ; direccion
	ei			;d4c8
	ld hl,(0f977h)		;d4c9   ; el puntero
	ld a,(0f97fh)		;d4cc   ; el ancho
	ld b,a			;d4cf
pinta_pieza_caracter:
	push bc			;d4d0
	push hl			;d4d1
	ld b,008h		;d4d2   ; ocho lineas
pinta_pieza_byte:
	ld a,(hl)			;d4d4   ; la cambian 0xD478 y 0xD4AD
	nop			;d4d5
	out (098h),a		;d4d6   ; a la VRAM
	add hl,de			;d4d8   ; a la linea de abajo del caracter: DE es el ancho
	djnz pinta_pieza_byte		;d4d9   ; ocho lineas
	pop hl			;d4db
	inc hl			;d4dc   ; el caracter siguiente
	pop bc			;d4dd
	djnz pinta_pieza_caracter		;d4de   ; todos los caracteres
	ld hl,(0f977h)		;d4e0   ; el puntero
	ld bc,00000h		;d4e3   ; 7 x ancho; lo escribe 0xD4A0
	add hl,bc			;d4e6   ; a la fila siguiente de la pieza
	ld (0f977h),hl		;d4e7   ; a el puntero
	pop hl			;d4ea
	inc h			;d4eb   ; una fila mas
	pop bc			;d4ec
	djnz pinta_pieza_fila		;d4ed   ; todas las filas
	ret			;d4ef
llena_pieza_bufer:
	ld hl,borra_linea		;d4f0   ; llenando con ceros: 0xD535
	jr pinta_pieza_bufer_2		;d4f3
pinta_pieza_bufer:
	ld hl,copia_linea		;d4f5   ; copiando: 0xD52D
pinta_pieza_bufer_2:
	ld (0d522h),hl		;d4f8   ; la rutina de copiar una linea
	ld a,(0f97fh)		;d4fb   ; ancho
	ld (0d520h),a		;d4fe   ; escribe dentro de la instruccion de 0xD51F
	ld b,a			;d501
	ld a,(0d3d6h)		;d502   ; 30 menos el ancho: el paso
	sub b			;d505
	ld (0d525h),a		;d506   ; escribe dentro de la instruccion de 0xD524
	ld (0d55ah),a		;d509   ; escribe dentro de la instruccion de 0xD559
	ld a,(0f976h)		;d50c   ; columna
	ld e,a			;d50f
	ld a,(0f975h)		;d510   ; el valor (o la columna)
	call direccion		;d513   ; HL = direccion en el bufer
	ld de,(0f977h)		;d516   ; el puntero
	ld a,(0f97dh)		;d51a   ; el alto
	ld b,a			;d51d
pinta_pieza_linea:
	push bc			;d51e
	ld b,004h		;d51f   ; el ancho lo escribe 0xD4FE
	call copia_linea		;d521   ; copia una linea (0xD52D) o la borra (0xD535)
	ld bc,00000h		;d524
	add hl,bc			;d527
	pop bc			;d528
	djnz pinta_pieza_linea		;d529   ; todas las lineas
	jr pinta_pieza_colores		;d52b   ; al acabar, los colores  (0xD53B)
copia_linea:
	ld a,(de)			;d52d
	nop			;d52e   ; un nop: el sitio justo para un and, or o xor (hl)
	ld (hl),a			;d52f   ; al bufer
	inc de			;d530
	inc hl			;d531
	djnz copia_linea		;d532
	ret			;d534
borra_linea:
	ld (hl),000h		;d535
	inc hl			;d537
	djnz borra_linea		;d538
	ret			;d53a
pinta_pieza_colores:
	ld hl,(0d3dbh)		;d53b   ; el sitio del bufer de colores
	ld a,(0f97dh)		;d53e   ; filas, una de mas
	srl a		;d541
	srl a		;d543
	srl a		;d545   ; lineas / 8
	inc a			;d547
	ld b,a			;d548
	ld a,(0d3ddh)		;d549   ; colorLetras
	ld (pinta_pieza_color+1),a		;d54c   ; escribe dentro de la instruccion de 0xD554
pinta_pieza_colores_fila:
	push bc			;d54f
	ld a,(0f97fh)		;d550   ; el ancho
	ld b,a			;d553
pinta_pieza_color:
	ld (hl),000h		;d554   ; el color lo escribe 0xD549
	inc hl			;d556
	djnz pinta_pieza_color		;d557   ; una fila
	ld bc,00000h		;d559   ; a la fila siguiente; lo escribe 0xD509
	add hl,bc			;d55c
	pop bc			;d55d
	djnz pinta_pieza_colores_fila		;d55e   ; todas
	ret			;d560

; ----------------------------------------------------------------------
; VPOKE: direccion en 0xF977 y valor en 0xF975
; ----------------------------------------------------------------------
vpoke:
	ld hl,(0f977h)		;d561   ; el puntero
	ld a,l			;d564
	di			;d565
	out (099h),a		;d566   ; al VDP: el byte bajo de la direccion, o el valor
	ld a,h			;d568
	or 040h		;d569   ; bit 6: escribir
	out (099h),a		;d56b   ; y el byte alto, o el numero de registro
	ei			;d56d
vpoke_2:
	ld a,(0f975h)		;d56e   ; el valor
	out (098h),a		;d571   ; a la VRAM
	ret			;d573
vpeek:
	ld hl,(0f977h)		;d574   ; el puntero
	ld a,l			;d577
	di			;d578
	out (099h),a		;d579   ; al VDP: el byte bajo de la direccion, o el valor
	ld a,h			;d57b
	out (099h),a		;d57c   ; y el byte alto, o el numero de registro
	ei			;d57e
	in a,(098h)		;d57f   ; lee
	ld (0f975h),a		;d581   ; a el valor (o la columna)
	ret			;d584

; ----------------------------------------------------------------------
; ===== EL ARRANQUE DE LA BIBLIOTECA =====
; Busca RAM para la pagina 1 (0x4000-0x7FFF), donde el MSX tiene el BASIC, y pone su propia interrupcion en modo 2
; ----------------------------------------------------------------------
arranca:
	di			;d585   ; nada de interrupciones mientras tanto
	in a,(099h)		;d586   ; borra el aviso del VDP
	pop hl			;d588   ; la direccion de vuelta, antes de cambiar de pila
	ld (0d448h),sp		;d589   ; la pila del BASIC, para volver
	ld sp,0f55ch		;d58d   ; la pila nueva
	push hl			;d590   ; la direccion de vuelta, en la pila nueva
	ld b,001h		;d591   ; que ranura hay en la pagina 1
	call ranura_de_pagina		;d593   ; A = su numero de ranura
	ld (0d442h),a		;d596   ; la del BASIC
	ld a,040h		;d599   ; busca RAM en la pagina 0x40
	ld (0d446h),a		;d59b
	call busca_ram		;d59e
	jr c,sin_ram		;d5a1   ; no hay
	ld a,(0d447h)		;d5a3   ; la ranura encontrada
	ld (0d443h),a		;d5a6
	ld hl,04111h		;d5a9   ; variables de 0x4111-0x4115 a cero
	ld bc,00005h		;d5ac
	call llena		;d5af
	call pone_registros		;d5b2   ; los registros del VDP
	ld a,0c3h		;d5b5   ; un jp en 0xFEE4, el gancho de escribir en pantalla de la BIOS: el rst 0x18 acaba en 0xDB37
	ld (0fee4h),a		;d5b7   ; 0xC3: jp
	ld hl,gancho_de_letra		;d5ba
	ld (0fee5h),hl		;d5bd
	ld hl,04000h		;d5c0   ; la tabla del modo 2: 257 bytes iguales a 0x41 en 0x4000-0x4100
	ld bc,00041h		;d5c3
arranca_tabla:
	ld (hl),c			;d5c6
	inc hl			;d5c7
	djnz arranca_tabla		;d5c8   ; 1 veces
	ld (hl),c			;d5ca
	ld a,0c3h		;d5cb   ; y en 0x4141, un jp a la interrupcion
	ld (04141h),a		;d5cd   ; a donde salta la interrupcion
	ld hl,interrupcion		;d5d0
	ld (04142h),hl		;d5d3
	ld a,040h		;d5d6   ; la tabla esta en la pagina 0x40
	ld i,a		;d5d8   ; I = 0x40
	im 2		;d5da   ; modo 2
	ei			;d5dc
	jp cls		;d5dd   ; borra la pantalla y vuelve
sin_ram:
	ld a,00dh		;d5e0   ; un salto de linea
	call 000a2h		;d5e2   ; BIOS CHPUT - Displays one character
	ld hl,0d451h		;d5e5   ; Insuficiente Ram+:
sin_ram_letra:
	ld a,(hl)			;d5e8
	cp 02bh		;d5e9   ; hasta el +
	jr z,sin_ram_fin		;d5eb
	call 000a2h		;d5ed   ; BIOS CHPUT - Displays one character
	inc hl			;d5f0
	jr sin_ram_letra		;d5f1
sin_ram_fin:
	ld a,0ffh		;d5f3   ; espera y reinicia el MSX
	call pausa		;d5f5
	rst 0			;d5f8   ; rst 0: arranque en frio
ranura_de_pagina:
	call 00138h		;d5f9   ; BIOS RSLREG - Reads the primary slot register | RSLREG: las cuatro ranuras primarias
	inc b			;d5fc
	push bc			;d5fd
ranura_de_pagina_corre:
	dec b			;d5fe   ; dos bits por pagina
	jr z,ranura_de_pagina_2		;d5ff
	rrca			;d601
	rrca			;d602   ; la pagina siguiente
	jr ranura_de_pagina_corre		;d603
ranura_de_pagina_2:
	and 003h		;d605
	ld e,a			;d607
	ld d,000h		;d608
	ld hl,0fcc1h		;d60a   ; EXPTBL: esta ampliada?
	add hl,de			;d60d
	ld e,a			;d60e
	ld a,(hl)			;d60f
	and 080h		;d610   ; bit 7: ampliada
	or e			;d612   ; ranura, con su bit 7
	ld e,a			;d613
	inc hl			;d614   ; y la ranura secundaria, en la copia de cuatro bytes mas alla
	inc hl			;d615
	inc hl			;d616
	inc hl			;d617
	ld a,(hl)			;d618
	pop bc			;d619
ranura_secundaria:
	dec b			;d61a
	jr z,ranura_secundaria_2		;d61b
	rrca			;d61d
	rrca			;d61e
	jr ranura_secundaria		;d61f
ranura_secundaria_2:
	rlca			;d621
	rlca			;d622
	and 00ch		;d623   ; bits 2 y 3: la secundaria
	or e			;d625
	ret			;d626
busca_ram:
	xor a			;d627   ; desde la ranura 0
busca_ram_ranura:
	ld (0d444h),a		;d628
	ld e,a			;d62b
	ld d,000h		;d62c
	ld hl,0fcc1h		;d62e   ; EXPTBL, que ranuras estan ampliadas
	add hl,de			;d631   ; su sitio en EXPTBL
	bit 7,(hl)		;d632   ; si esta ampliada, mira sus cuatro
	jr nz,busca_ram_ampliada		;d634   ; si
	ld a,(0d446h)		;d636
	ld h,a			;d639
	ld a,(0d444h)		;d63a
	ld (0d447h),a		;d63d
	call 00024h		;d640   ; BIOS ENASLT - Switches to specified slot and page definitively | ENASLT: la pone en la pagina
	call es_ram		;d643   ; es RAM?
	jr nz,busca_ram_siguiente		;d646   ; no
	xor a			;d648   ; carry a cero: encontrada
	ret			;d649
busca_ram_siguiente:
	ld a,(0d444h)		;d64a
	inc a			;d64d
	cp 004h		;d64e
	jr c,busca_ram_ranura		;d650   ; las cuatro
	scf			;d652   ; carry: no hay
	ret			;d653
busca_ram_ampliada:
	xor a			;d654
busca_ram_secundaria:
	ld (0d445h),a		;d655
	rlca			;d658
	rlca			;d659
	and 00ch		;d65a   ; la secundaria, en los bits 2 y 3
	set 7,a		;d65c   ; bit 7: ranura ampliada
	ld e,a			;d65e
	ld a,(0d444h)		;d65f
	or e			;d662   ; mas la primaria
	ld e,a			;d663
	ld a,(0d446h)		;d664
	ld h,a			;d667
	ld a,e			;d668
	ld (0d447h),a		;d669
	call 00024h		;d66c   ; BIOS ENASLT - Switches to specified slot and page definitively | ENASLT
	call es_ram		;d66f   ; es RAM?
	jr nz,busca_ram_sig_secundaria		;d672
	xor a			;d674
	ret			;d675
busca_ram_sig_secundaria:
	ld a,(0d445h)		;d676
	inc a			;d679
	cp 004h		;d67a
	jr c,busca_ram_secundaria		;d67c   ; las cuatro
	jr busca_ram_siguiente		;d67e   ; a busca_ram_siguiente

; ----------------------------------------------------------------------
; Escribe DiNaMiC al principio de la pagina y mira si se queda escrito
; ----------------------------------------------------------------------
es_ram:
	ld a,(0d446h)		;d680
	ld d,a			;d683   ; DE = 0x4000
	ld e,000h		;d684
	ld hl,0d44ah		;d686   ; los siete bytes de 0xD44A
	push de			;d689
	push hl			;d68a
	ld bc,00007h		;d68b
	ldir		;d68e   ; escribe la firma
	pop hl			;d690
	pop de			;d691
	ld b,007h		;d692
es_ram_compara:
	ld a,(de)			;d694
	cp (hl)			;d695
	ret nz			;d696   ; no se ha quedado: no es RAM
	inc de			;d697
	inc hl			;d698
	djnz es_ram_compara		;d699   ; los siete
	ret			;d69b

; ----------------------------------------------------------------------
; Quita la interrupcion propia y espera una de tres teclas para reiniciar el MSX. Solo se llega con una tecla de codigo 5, y en la tabla
; de 0xD3F1 no hay ninguna
; ----------------------------------------------------------------------
sal_del_juego:
	di			;d69c
	ld a,0c9h		;d69d   ; un ret en el gancho
	ld (0fee4h),a		;d69f   ; a el gancho de escribir letras de la BIOS
	im 1		;d6a2   ; modo 1, el de la BIOS
sal_espera:
	call lee_filas		;d6a4
	ld a,025h		;d6a7   ; P
	call mira_tecla		;d6a9   ; la tecla 37
	jp z,reinicia_2		;d6ac   ; si esta pulsada
	ld a,01ch		;d6af   ; G
	call mira_tecla		;d6b1   ; la tecla 28
	jr z,reinicia_1		;d6b4   ; si esta pulsada
	ld a,027h		;d6b6   ; R
	call mira_tecla		;d6b8   ; la tecla 39
	jr nz,sal_espera		;d6bb   ; si no esta pulsada
	call reinicia_3		;d6bd
reinicia_1:
	jp 00000h		;d6c0   ; BIOS CHKRAM - Tests RAM and sets RAM slot for the system  [alias: STARTUP, RESET, BOOT]
reinicia_2:
	jp 00000h		;d6c3   ; BIOS CHKRAM - Tests RAM and sets RAM slot for the system  [alias: STARTUP, RESET, BOOT]
reinicia_3:
	jp 00000h		;d6c6   ; BIOS CHKRAM - Tests RAM and sets RAM slot for the system  [alias: STARTUP, RESET, BOOT]
vuelve_al_basic:
	ld h,040h		;d6c9   ; pagina 0x40
	ld a,(0d442h)		;d6cb   ; la ranura del BASIC
	call 00024h		;d6ce   ; BIOS ENASLT - Switches to specified slot and page definitively
	call 0006ch		;d6d1   ; BIOS INITXT - Switches to SCREEN 0 (text screen with 40*24 characters) | INITXT
	ei			;d6d4   ; y las interrupciones de la BIOS
	ld sp,(0d448h)		;d6d5   ; la pila de antes
	ret			;d6d9
v_409b:
	jp 0409bh		;d6da   ; jp 0x409B, un sitio que no es de nada. Nadie entra por aqui

; ----------------------------------------------------------------------
; ===== LA INTERRUPCION ===== Una vez por cuadro: musica o efecto, reloj y teclado
; ----------------------------------------------------------------------
interrupcion:
	di			;d6dd   ; no a medias
	push af			;d6de
	in a,(099h)		;d6df   ; el VDP avisa con el bit 7
	and a			;d6e1
	jp p,interrupcion_fin		;d6e2   ; no era el
	push bc			;d6e5
	push hl			;d6e6
	push de			;d6e7
	push ix		;d6e8
	push iy		;d6ea   ; todos los registros que se usan
	call nada_de_musica		;d6ec   ; la musica o el efecto: la direccion la escribe el programa. En la cinta, un ret
	call reloj		;d6ef   ; el reloj
	call mira_teclado		;d6f2   ; el teclado
	pop iy		;d6f5
	pop ix		;d6f7
	pop de			;d6f9
	pop hl			;d6fa
	pop bc			;d6fb
interrupcion_fin:
	pop af			;d6fc
	ei			;d6fd   ; otra vez
nada_de_musica:
	ret			;d6fe
reloj:
	ld hl,(04111h)		;d6ff   ; cuadros desde el arranque
	inc hl			;d702
	ld (04111h),hl		;d703   ; a cuadros
	ld a,h			;d706
	or l			;d707
	jr nz,reloj_azar		;d708   ; no ha dado la vuelta
	ld hl,04113h		;d70a   ; el tercer byte
	inc (hl)			;d70d
reloj_azar:
	ld hl,(04114h)		;d70e   ; y la semilla del azar cambia tambien en cada cuadro
	inc hl			;d711
	ld (04114h),hl		;d712   ; a la semilla
	ret			;d715
mira_teclado:
	call lee_filas		;d716
	jp que_tecla		;d719
cls:
	call apaga_pantalla		;d71c   ; la pantalla, apagada
	ld hl,00000h		;d71f   ; el cursor, arriba a la izquierda
	ld (04102h),hl		;d722   ; a fila del cursor
	ld bc,01800h		;d725   ; patrones a cero
	xor a			;d728
	call llena_vram		;d729
	ld hl,02000h		;d72c   ; colores al de 0xD1BC
	ld bc,01800h		;d72f
	ld a,0e1h		;d732
	call llena_vram		;d734   ; 0x1800 bytes
	ld hl,01800h		;d737   ; nombres 0-255 tres veces
	ld bc,00300h		;d73a
	xor a			;d73d
	call cuenta_en_vram		;d73e   ; 768 nombres
pantallaPuesta:
	nop			;d741   ; un hueco usado de variable: con 1, la pantalla ya se ha encendido. Al borrar se pasa por encima: el 0 es un nop; el 1, un ld bc que se come lo de detras
apunta_y_enciende:
	ld a,001h		;d742
	ld (pantallaPuesta),a		;d744   ; escribe dentro de la instruccion de 0xD741
enciende_pantalla:
	ld hl,0d3e6h		;d747
	set 6,(hl)		;d74a   ; bit 6: pantalla encendida
registro_1:
	ld b,(hl)			;d74c
	ld c,001h		;d74d
escribe_registro:
	ld a,b			;d74f   ; el valor en B y el registro en C
	out (099h),a		;d750   ; al VDP: el byte bajo de la direccion, o el valor
	ld a,c			;d752
	or 080h		;d753   ; bit 7: es un registro
	out (099h),a		;d755   ; y el byte alto, o el numero de registro
	ret			;d757
apaga_pantalla:
	ld hl,0d3e6h		;d758
	res 6,(hl)		;d75b   ; bit 6 a cero: apagada
	jr registro_1		;d75d
pone_registros:
	ld hl,0d3ech		;d75f   ; del 7 al 0
	ld c,007h		;d762
pone_registro:
	ld b,(hl)			;d764
	call escribe_registro		;d765
	dec hl			;d768
	dec c			;d769
	jp p,pone_registro		;d76a   ; los ocho
	ret			;d76d
llena_vram:
	ld e,a			;d76e
	ld a,l			;d76f   ; direccion de escritura
	out (099h),a		;d770   ; al VDP: el byte bajo de la direccion, o el valor
	ld a,h			;d772
	or 040h		;d773
	out (099h),a		;d775   ; direccion
llena_vram_byte:
	ld a,e			;d777
	out (098h),a		;d778   ; un byte
	dec bc			;d77a
	ld a,b			;d77b
	or c			;d77c
	jr nz,llena_vram_byte		;d77d   ; todos
	ret			;d77f
cuenta_en_vram:
	ld e,a			;d780
	ld a,l			;d781   ; direccion de escritura
	out (099h),a		;d782   ; al VDP: el byte bajo de la direccion, o el valor
	ld a,h			;d784
	or 040h		;d785
	out (099h),a		;d787   ; y el byte alto, o el numero de registro
cuenta_en_vram_byte:
	ld a,e			;d789
	out (098h),a		;d78a   ; el nombre
	inc e			;d78c   ; 0, 1, 2... 255 y vuelta a empezar
	dec bc			;d78d
	ld a,b			;d78e
	or c			;d78f
	jr nz,cuenta_en_vram_byte		;d790   ; todos
	ret			;d792

; ----------------------------------------------------------------------
; Llena con ceros
; ----------------------------------------------------------------------
llena:
	ld (hl),000h		;d793   ; el byte
	push hl			;d795   ; y se copia hacia delante
	pop de			;d796
	inc de			;d797
	dec bc			;d798
	ldir		;d799   ; el byte se va copiando a si mismo
	ret			;d79b
borde:
	ld (0d3ech),a		;d79c
	ld b,a			;d79f
	ld c,007h		;d7a0   ; registro 7 del VDP
	jr escribe_registro		;d7a2   ; a escribe_registro
papel:
	ld b,a			;d7a4   ; cambia los cuatro bits de abajo del color
	ld a,(0d3ddh)		;d7a5   ; colorLetras
	and 0f0h		;d7a8   ; se queda con la tinta
	jr junta_color		;d7aa
tinta:
	rlca			;d7ac   ; y los de arriba
	rlca			;d7ad
	rlca			;d7ae
	rlca			;d7af   ; a los cuatro bits de arriba
	ld b,a			;d7b0
	ld a,(0d3ddh)		;d7b1   ; colorLetras
	and 00fh		;d7b4
junta_color:
	or b			;d7b6   ; y los dos juntos
	ld (0d3ddh),a		;d7b7   ; a colorLetras
	ret			;d7ba
lee_teclado:
	di			;d7bb
	call lee_filas		;d7bc
	ei			;d7bf
	ret			;d7c0
lee_filas:
	ld hl,04104h		;d7c1   ; a 0x4104: nueve filas de teclas y dos de palanca
	xor a			;d7c4
lee_fila:
	push af			;d7c5
	call 00141h		;d7c6   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | SNSMAT
	di			;d7c9
	ld (hl),a			;d7ca   ; su fila
	inc hl			;d7cb
	pop af			;d7cc
	inc a			;d7cd
	cp 009h		;d7ce
	jr c,lee_fila		;d7d0   ; nueve filas
	ld a,001h		;d7d2   ; los dos mandos: su palanca y su boton
	ld (04121h),a		;d7d4   ; a que mando
	call lee_mando		;d7d7
	ld a,003h		;d7da   ; mando 2
	ld (04121h),a		;d7dc   ; a que mando
	dec a			;d7df   ; y su puerto
lee_mando:
	push hl			;d7e0
	call 000d5h		;d7e1   ; BIOS GTSTCK - Returns the joystick status | GTSTCK
	di			;d7e4
	ld hl,0d439h		;d7e5   ; el bit que toca
	ld e,a			;d7e8
	ld d,000h		;d7e9
	add hl,de			;d7eb
	ld a,(hl)			;d7ec   ; el dibujo de bits de esa direccion
	pop hl			;d7ed
	ld (hl),a			;d7ee
	push hl			;d7ef
	ld a,(04121h)		;d7f0   ; que mando
	call 000d8h		;d7f3   ; BIOS GTTRIG - Returns current trigger status | GTTRIG
	di			;d7f6
	pop hl			;d7f7
	cp 0ffh		;d7f8   ; no pulsado
	jr nz,lee_mando_fin		;d7fa
	res 0,(hl)		;d7fc   ; con el boton, el bit 0
lee_mando_fin:
	inc hl			;d7fe
	ret			;d7ff

; ----------------------------------------------------------------------
; Busca la primera tecla pulsada; deja su numero en 0x410F y su letra en 0x4110
; ----------------------------------------------------------------------
que_tecla:
	ld hl,04104h		;d800   ; las filas del teclado
	ld b,00ah		;d803
que_tecla_fila:
	ld a,(hl)			;d805
	cp 0ffh		;d806
	jr z,que_tecla_siguiente		;d808   ; nada en esta fila
	ld c,000h		;d80a
que_tecla_bit:
	rrca			;d80c
	jr nc,que_tecla_numero		;d80d   ; aqui esta
	inc c			;d80f
	jr que_tecla_bit		;d810
que_tecla_numero:
	ld a,00ah		;d812
	sub b			;d814   ; fila = 10 - las que quedan
	rlca			;d815   ; fila x 8 + bit
	rlca			;d816
	rlca			;d817
	add a,c			;d818
	ld (0410fh),a		;d819   ; a numero de la tecla
	ld e,a			;d81c
	ld d,000h		;d81d
	ld hl,(0d3efh)		;d81f   ; su letra
	add hl,de			;d822
	ld a,(hl)			;d823
	cp 005h		;d824
	jp z,sal_del_juego		;d826   ; adios
que_tecla_guarda:
	ld (04110h),a		;d829   ; a su letra
	ret			;d82c
que_tecla_siguiente:
	inc hl			;d82d
	djnz que_tecla_fila		;d82e   ; las diez filas
	ld (0410fh),a		;d830   ; 0xFF: ninguna
	jr que_tecla_guarda		;d833
mira_tecla:
	ld l,a			;d835
	srl l		;d836   ; numero / 8, la fila
	srl l		;d838
	srl l		;d83a   ; / 8
	ld bc,04104h		;d83c   ; las filas del teclado
	ld h,000h		;d83f
	add hl,bc			;d841
	and 007h		;d842   ; numero mod 8, el bit
	rlca			;d844
	rlca			;d845
	rlca			;d846
	or 046h		;d847   ; 0x46 + 8 x bit: el segundo byte de bit n,(hl)
	ld (0d84dh),a		;d849   ; el bit, escrito dentro del propio bit n,(hl)
	bit 0,(hl)		;d84c   ; bit n: 0 si esta pulsada
	ret			;d84e
inkey:
	call mira_tecla		;d84f
	ld h,000h		;d852
	jr z,inkey_si		;d854   ; pulsada
	ld a,0ffh		;d856   ; 0xFF si no esta pulsada
	ld l,a			;d858
	ret			;d859
inkey_si:
	xor a			;d85a   ; 0 si lo esta
	ld l,a			;d85b
	ret			;d85c

; ----------------------------------------------------------------------
; RND: la semilla por 41 (sumas y desplazamientos), sin el bit 15
; ----------------------------------------------------------------------
azar:
	push de			;d85d
	ld hl,(04114h)		;d85e   ; la semilla
	ld d,h			;d861
	ld e,l			;d862
	add hl,hl			;d863
	add hl,hl			;d864   ; x 4
	add hl,de			;d865   ; x 5
	add hl,hl			;d866
	add hl,hl			;d867
	add hl,hl			;d868   ; x 40
	add hl,de			;d869   ; x 41
	res 7,h		;d86a   ; sin signo
	ld (04114h),hl		;d86c   ; a la semilla
	ld a,l			;d86f   ; el byte bajo, para quien quiera un byte
	pop de			;d870
	ret			;d871
azar_entre:
	ld de,(0f975h)		;d872   ; los dos limites
	ld hl,(0f977h)		;d876   ; el puntero
	push de			;d879
	xor a			;d87a
	sbc hl,de		;d87b   ; lo que va de uno a otro
	push hl			;d87d
	pop bc			;d87e
	ld hl,07fffh		;d87f
	call divide		;d882   ; paso
	push hl			;d885
	call azar		;d886   ; el azar, a escala
	pop bc			;d889
	call divide		;d88a   ; azar / paso
	pop de			;d88d
	add hl,de			;d88e   ; mas el primero
	ld (0f975h),hl		;d88f   ; a el valor (o la columna)
	ret			;d892
doke:
	ex de,hl			;d893
	ld (hl),e			;d894   ; la palabra
	inc hl			;d895
	ld (hl),d			;d896
	inc hl			;d897
	ex de,hl			;d898
	ret			;d899

; ----------------------------------------------------------------------
; ===== INPUT ===== Que letras se admiten: aqui 0-9 y A-F
; ----------------------------------------------------------------------
letra_hexa:
	cp 030h		;d89a
	jr c,input_tecla		;d89c   ; menor que el 0
	cp 03ah		;d89e
	jr c,cifra		;d8a0   ; 0 a 9
	cp 041h		;d8a2
	jr c,input_tecla		;d8a4   ; entre el 9 y la A
	cp 047h		;d8a6
	jr nc,input_tecla		;d8a8   ; mayor que la F
	rst 18h			;d8aa   ; la pinta
	sub 037h		;d8ab   ; A = 10
	jr input_guarda		;d8ad   ; a input_guarda
letra_decimal:
	cp 026h		;d8af   ; un & cambia a hexadecimal
	jr nz,letra_decimal_2		;d8b1   ; no lo es
	rst 18h			;d8b3
	jr input_hexa		;d8b4
letra_decimal_2:
	cp 030h		;d8b6
	jr c,input_tecla		;d8b8   ; no es cifra: otra tecla
	cp 03ah		;d8ba
	jr nc,input_tecla		;d8bc   ; tampoco
cifra:
	rst 18h			;d8be   ; la pinta y la pasa a numero
	sub 030h		;d8bf   ; 0 a 9
	jr input_guarda		;d8c1   ; a input_guarda
input_numero:
	ld bc,0000ah		;d8c3   ; base 10, cinco cifras
	ld a,005h		;d8c6
	ld de,letra_decimal		;d8c8
	jr input		;d8cb
input_hexa:
	ld bc,00010h		;d8cd   ; base 16, cuatro cifras
	ld a,004h		;d8d0
	ld de,letra_hexa		;d8d2
	jr input		;d8d5
input_texto:
	ld bc,00000h		;d8d7   ; base 0: letras sin convertir
	ld a,(0f975h)		;d8da   ; el valor (o la columna)
	ld de,input_pinta		;d8dd
input:
	nop			;d8e0   ; cuatro nop donde la biblioteca guardaba la rutina que mira cada letra
	nop			;d8e1
	nop			;d8e2
	nop			;d8e3
	ld (0411eh),a		;d8e4   ; a cifras que caben, o 0xC9 al imprimir
	ld (0411fh),bc		;d8e7   ; a la base
	ld de,04146h		;d8eb   ; las cifras tecleadas
	ld b,000h		;d8ee
input_cursor:
	ld a,05fh		;d8f0   ; el cursor: lo pinta y vuelve atras
	rst 18h			;d8f2
	ld a,008h		;d8f3
	rst 18h			;d8f5   ; y atras: el cursor se queda encima
	ld a,0ffh		;d8f6
	ld (de),a			;d8f8   ; fin de lo tecleado
input_tecla:
	call espera_tecla_lib		;d8f9
	cp 00dh		;d8fc   ; RETURN acaba
	jr z,L_D924		;d8fe
	cp 010h		;d900   ; borrar
	jr z,input_borra		;d902   ; a input_borra
	cp 020h		;d904   ; los codigos de control no valen
	jr c,input_tecla		;d906
	cp 05bh		;d908
	jr nc,input_tecla		;d90a
	nop			;d90c   ; y siete nop donde la llamaba: aqui se admite cualquier letra
	nop			;d90d
	nop			;d90e
	nop			;d90f
	nop			;d910
	nop			;d911
	nop			;d912
input_pinta:
	rst 18h			;d913   ; la pinta
input_guarda:
	ld (de),a			;d914   ; y la guarda
	inc de			;d915
	ld a,0ffh		;d916
	ld (de),a			;d918
	inc b			;d919   ; una mas
	ld a,b			;d91a
	ld hl,0411eh		;d91b   ; cifras que caben, o 0xC9 al imprimir
	cp (hl)			;d91e   ; con todas las cifras acaba solo, sin RETURN
	jr c,input_cursor		;d91f   ; caben mas
input_fin:
	ld (04123h),a		;d921   ; con que tecla ha acabado
L_D924:
	ld a,020h		;d924   ; borra el cursor
	rst 18h			;d926
	ld a,(0411fh)		;d927   ; base 0: solo interesa el largo
	or a			;d92a
	jr nz,input_convierte		;d92b   ; si la base no es 0
	ld a,b			;d92d   ; cuantas
	ld (0f975h),a		;d92e   ; a el valor (o la columna)
	ret			;d931
input_convierte:
	ld de,04146h		;d932   ; las cifras tecleadas
	ld hl,00000h		;d935
	xor a			;d938
	ld (04122h),a		;d939   ; a hay signo menos
input_convierte_una:
	ld a,(de)			;d93c   ; cada cifra
	cp 02dh		;d93d   ; hay un menos: el resultado cambiara de signo
	jr nz,input_convierte_cifra		;d93f
	ld a,001h		;d941
	ld (04122h),a		;d943   ; a hay signo menos
	jr input_convierte_sig		;d946
input_convierte_cifra:
	cp 0ffh		;d948
	jr z,input_signo		;d94a   ; fin de lo tecleado
	push af			;d94c
	ld bc,(0411fh)		;d94d   ; lo que hay por la base, mas la cifra, sin mirar si se pasa de 16 bits
	call multiplica		;d951   ; por la base
	pop af			;d954
	ld c,a			;d955
	ld b,000h		;d956
	add hl,bc			;d958   ; mas la cifra
input_convierte_sig:
	inc de			;d959
	jr input_convierte_una		;d95a
input_signo:
	ld a,(04122h)		;d95c   ; hay signo menos
	or a			;d95f
	ret z			;d960   ; no lo habia
cambia_signo:
	ld a,h			;d961   ; complemento a dos
	cpl			;d962
	ld h,a			;d963
	ld a,l			;d964
	cpl			;d965
	ld l,a			;d966
	inc hl			;d967   ; y uno mas
	ret			;d968
input_borra:
	ld a,b			;d969
	or a			;d96a
	jr z,input_cursor		;d96b   ; nada que borrar
	dec de			;d96d
	dec b			;d96e   ; una cifra menos
	ld a,020h		;d96f
	rst 18h			;d971   ; borra el cursor
	ld a,008h		;d972
	rst 18h			;d974   ; y dos atras
	ld a,010h		;d975
input_borra_2:
	rst 18h			;d977
	jp input_cursor		;d978
multiplica:
	push de			;d97b
	ld de,00000h		;d97c
	ex de,hl			;d97f
	ld a,010h		;d980   ; dieciseis bits
multiplica_bit:
	srl b		;d982
	rr c		;d984   ; el bit que toca del segundo
	jr nc,multiplica_dobla		;d986
	add hl,de			;d988   ; suma
multiplica_dobla:
	sla e		;d989   ; el primero, por dos
	rl d		;d98b
	dec a			;d98d
	jr nz,multiplica_bit		;d98e   ; los dieciseis
	pop de			;d990
	ret			;d991
divide:
	push de			;d992
	ld de,00000h		;d993
	ex de,hl			;d996
	ld a,010h		;d997
divide_bit:
	rl e		;d999   ; baja el bit siguiente
	rl d		;d99b
	adc hl,hl		;d99d
	sbc hl,bc		;d99f   ; cabe?
	jr nc,divide_guarda		;d9a1
	add hl,bc			;d9a3   ; no: se repone
divide_guarda:
	ccf			;d9a4
	dec a			;d9a5
	jr nz,divide_bit		;d9a6   ; los dieciseis
	rl e		;d9a8
	rl d		;d9aa
	ld (0411ah),hl		;d9ac   ; el resto, a 0x411A
	ex de,hl			;d9af   ; HL, el cociente
	pop de			;d9b0
	ret			;d9b1
multiplica_byte:
	ld l,a			;d9b2
	ld b,008h		;d9b3
	xor a			;d9b5
multiplica_byte_bit:
	srl c		;d9b6
	jr nc,multiplica_byte_dobla		;d9b8
	add a,l			;d9ba   ; suma
multiplica_byte_dobla:
	sla l		;d9bb
	djnz multiplica_byte_bit		;d9bd   ; ocho bits
	ret			;d9bf
divide_byte:
	ld l,a			;d9c0
	xor a			;d9c1
	ld b,008h		;d9c2
divide_byte_bit:
	rl l		;d9c4
	adc a,a			;d9c6
	sbc a,c			;d9c7   ; cabe?
	jr nc,divide_byte_guarda		;d9c8
	add a,c			;d9ca   ; no: se repone
divide_byte_guarda:
	ccf			;d9cb
	djnz divide_byte_bit		;d9cc   ; ocho bits
	rl l		;d9ce
	ld (0411ah),a		;d9d0   ; a el resto
	ld a,l			;d9d3
	ret			;d9d4

; ----------------------------------------------------------------------
; Con la columna en E y la linea en A: HL = bufer de patrones + linea x ancho + columna; 0xD1BA = lo mismo en el de colores, con linea / 8
; ----------------------------------------------------------------------
direccion:
	ld d,000h		;d9d5
	push de			;d9d7
	ld e,a			;d9d8
	push de			;d9d9
	ld hl,00000h		;d9da
	ld ix,00000h		;d9dd
	ld a,(0d3d6h)		;d9e1   ; ancho del bufer
	ld b,006h		;d9e4
direccion_bit:
	rrca			;d9e6
	jr nc,direccion_dobla		;d9e7   ; ese bit del ancho no esta
	add hl,de			;d9e9   ; suma
direccion_dobla:
	sla e		;d9ea
	rl d		;d9ec   ; columna, por dos
	djnz direccion_bit		;d9ee   ; seis bits: el ancho es menor de 64
	pop de			;d9f0
	srl e		;d9f1   ; linea / 8
	srl e		;d9f3
	srl e		;d9f5
	ld a,(0d3d6h)		;d9f7   ; anchoBufer
	ld b,006h		;d9fa
direccion_color_bit:
	rrca			;d9fc
	jr nc,direccion_color_dobla		;d9fd
	add ix,de		;d9ff   ; suma
direccion_color_dobla:
	sla e		;da01
	rl d		;da03
	djnz direccion_color_dobla		;da05   ; 6 veces
	pop bc			;da07
	ld de,(0d3d9h)		;da08   ; mas el principio del bufer de colores
	add ix,de		;da0c
	add ix,bc		;da0e   ; y la columna
	ld (0d3dbh),ix		;da10   ; a pColorAqui
	ld de,(0d3d7h)		;da14   ; y el de patrones
	add hl,de			;da18
	add hl,bc			;da19   ; y la columna
	ret			;da1a
pausa:
	or a			;da1b   ; PAUSE 0 espera una tecla
	jr nz,pausa_veces		;da1c
espera_tecla_lib:
	push hl			;da1e
	push bc			;da1f
	push de			;da20
espera_soltar:
	call espera_y_lee		;da21
	ld a,(04110h)		;da24   ; su letra
	cp 0ffh		;da27
	jr nz,espera_soltar		;da29   ; primero, que se suelte la que hubiera
espera_pulsar:
	call espera_y_lee		;da2b
	ld a,(04110h)		;da2e   ; su letra
	cp 0ffh		;da31
	jr z,espera_pulsar		;da33   ; y luego, que se pulse otra
	pop de			;da35
	pop bc			;da36
	pop hl			;da37
	ret			;da38
pausa_veces:
	ld b,a			;da39
pausa_vuelta:
	ld hl,00362h		;da3a   ; 866 vueltas
pausa_bucle:
	dec hl			;da3d
	ld a,h			;da3e
	or l			;da3f
	jr nz,pausa_bucle		;da40   ; unos 27 milisegundos
	djnz pausa_vuelta		;da42   ; tantas veces como diga A
	ret			;da44
espera_y_lee:
	ld a,005h		;da45   ; una pausa corta, contra los rebotes
	call pausa_veces		;da47
	call lee_teclado		;da4a
	jp que_tecla		;da4d
imprime_byte:
	ld l,a			;da50
	ld h,000h		;da51

; ----------------------------------------------------------------------
; Los numeros son enteros con signo: del 32768 en adelante salen como negativos
; ----------------------------------------------------------------------
imprime_numero:
	xor a			;da53
	ld (04122h),a		;da54   ; a hay signo menos
	bit 7,h		;da57   ; negativo?
	jr z,imprime_modo		;da59   ; no: directo a las cifras
	ld a,02dh		;da5b   ; un menos
	ld (04122h),a		;da5d   ; a hay signo menos
	call cambia_signo		;da60   ; y el numero, en positivo
imprime_modo:
	ld a,(0d3d2h)		;da63   ; como se tratan los ceros de delante
	cp 001h		;da66
	jr c,imprime_modo_0		;da68   ; modo 0
	jr z,imprime_modo_1		;da6a   ; modo 1
	ld bc,cero_es_espacio		;da6c
	xor a			;da6f
	jr imprime_base		;da70
imprime_modo_0:
	call imprime_menos		;da72
	ld bc,cero_se_salta		;da75
	ld a,0c9h		;da78   ; un ret: el signo ya ha salido
	jr imprime_base		;da7a
imprime_modo_1:
	ld bc,cero_se_imprime		;da7c
	xor a			;da7f
imprime_base:
	ld (0411ch),bc		;da80   ; a la rutina que decide
	ld (0411eh),a		;da84   ; a cifras que caben, o 0xC9 al imprimir
	ld a,(0d3d3h)		;da87   ; en hexadecimal?
	or a			;da8a
	jr z,imprime_decimal		;da8b   ; no
	ld a,h			;da8d
	call nibble_alto		;da8e   ; cuatro cifras hexadecimales
	call imprime_cifra		;da91
	ld a,h			;da94
	call nibble_bajo		;da95
	call imprime_cifra		;da98
	ld a,l			;da9b
	call nibble_alto		;da9c
	call imprime_cifra		;da9f
	ld a,l			;daa2
	call nibble_bajo		;daa3
	jr imprime_unidades		;daa6
imprime_decimal:
	ld de,input_cursor		;daa8   ; restando 10000, 1000, 100 y 10
	call cifra_decimal		;daab
	ld de,0fc18h		;daae
	call cifra_decimal		;dab1
	ld de,0ff9ch		;dab4
	call cifra_decimal		;dab7
	ld de,0fff6h		;daba
	call cifra_decimal		;dabd
	ld a,l			;dac0   ; las unidades
	add a,030h		;dac1
imprime_unidades:
	rst 18h			;dac3   ; la ultima cifra sale siempre
	ld a,(0411eh)		;dac4   ; cifras que caben, o 0xC9 al imprimir
	or a			;dac7
	ret nz			;dac8   ; el signo ya ha salido
imprime_menos:
	ld a,(04122h)		;dac9   ; hay signo menos
	or a			;dacc
	ret z			;dacd   ; no hay signo
	rst 18h			;dace
	ret			;dacf
cifra_decimal:
	ld c,02fh		;dad0   ; una antes del 0
cifra_decimal_resta:
	inc c			;dad2
	add hl,de			;dad3   ; resta
	jr c,cifra_decimal_resta		;dad4   ; cabe otra vez
	ex de,hl			;dad6
	ld a,d			;dad7
	call cambia_signo		;dad8
	cpl			;dadb
	add hl,de			;dadc   ; repone lo restado de mas
	ld d,a			;dadd
	ld a,c			;dade   ; la cifra
imprime_cifra:
	push hl			;dadf
	ld hl,(0411ch)		;dae0   ; la rutina que decide
	jp (hl)			;dae3   ; a 0xDAE4, 0xDAF1 o 0xDAF4, segun lo que haya que hacer con los ceros
cero_se_salta:
	pop hl			;dae4
	cp 030h		;dae5
	ret z			;dae7   ; un cero de delante: nada
primera_cifra:
	ld bc,cero_se_imprime		;dae8   ; desde ahora se imprimen todas
	ld (0411ch),bc		;daeb   ; a la rutina que decide
	rst 18h			;daef
	ret			;daf0
cero_se_imprime:
	pop hl			;daf1
	rst 18h			;daf2
	ret			;daf3
cero_es_espacio:
	pop hl			;daf4
	cp 030h		;daf5
	jr nz,primera_cifra		;daf7   ; cifra distinta de cero
	ld a,020h		;daf9
	rst 18h			;dafb
	ret			;dafc
nibble_alto:
	and 0f0h		;dafd
	rra			;daff
	rra			;db00
	rra			;db01
	rra			;db02
nibble_a_letra:
	add a,030h		;db03
	cp 03ah		;db05
	ret c			;db07   ; 0 a 9
	add a,007h		;db08   ; A a F
	ret			;db0a
nibble_bajo:
	and 00fh		;db0b
	jr nibble_a_letra		;db0d
imprime_texto:
	pop hl			;db0f   ; el texto va detras del call
	ld a,(hl)			;db10
	inc hl			;db11
	push hl			;db12   ; la direccion de vuelta, detras del texto
	or a			;db13   ; el 0 lo acaba y se sigue por ahi
	ret z			;db14   ; se acabo el texto
	rst 18h			;db15   ; letra a letra
	jr imprime_texto		;db16
color_de_letra_vram:
	ld a,l			;db18
	di			;db19
	out (099h),a		;db1a   ; al VDP: el byte bajo de la direccion, o el valor
	ld a,h			;db1c
	add a,020h		;db1d   ; 0x2000 mas arriba, los colores
	out (099h),a		;db1f   ; direccion
	ei			;db21
	ld de,0d3ddh		;db22   ; colorLetras
	ld b,008h		;db25
color_de_letra_linea:
	ld a,(de)			;db27
	out (098h),a		;db28   ; ocho veces
	nop			;db2a
	inc de			;db2b
	djnz color_de_letra_linea		;db2c   ; 8 veces
	ret			;db2e
color_de_letra_bufer:
	ld hl,(0d3dbh)		;db2f   ; pColorAqui
	ld a,(0d3ddh)		;db32   ; colorLetras
	ld (hl),a			;db35
	ret			;db36

; ----------------------------------------------------------------------
; ===== PINTAR UNA LETRA ===== Aqui llega el rst 0x18 por el gancho de la BIOS (0xFEE4)
; ----------------------------------------------------------------------
gancho_de_letra:
	push bc			;db37
	push de			;db38
	push hl			;db39
	call pinta_letra		;db3a   ; la pinta
	pop hl			;db3d
	pop de			;db3e
	pop bc			;db3f
	pop af			;db40   ; tira las dos direcciones de la BIOS y no vuelve a ella
	pop af			;db41
	ret			;db42
pinta_letra:
	cp 020h		;db43   ; los codigos de control
	jr nc,pinta_letra_normal		;db45   ; no es de control
	cp 00dh		;db47
	jp z,linea_nueva		;db49   ; 13: linea nueva
	cp 008h		;db4c
	jp z,atras		;db4e   ; 8: atras
	cp 009h		;db51
	jp z,tabulador		;db53   ; 9: tabulador
	cp 010h		;db56
	jp z,borra_letra		;db58   ; 16: borra
pinta_letra_normal:
	ld l,a			;db5b
	ld h,000h		;db5c
	add hl,hl			;db5e   ; ocho bytes por letra
	add hl,hl			;db5f
	add hl,hl			;db60
	ld de,(0d3edh)		;db61   ; pLetras
	add hl,de			;db65   ; HL, su dibujo
	ld a,(0d3d5h)		;db66   ; a la pantalla o al bufer?
	or a			;db69
	jr nz,pinta_letra_bufer		;db6a   ; al bufer
	ex de,hl			;db6c
	ld a,(04103h)		;db6d   ; columna x 8
	rlca			;db70
	rlca			;db71
	rlca			;db72
	ld l,a			;db73
	di			;db74
	out (099h),a		;db75   ; al VDP: el byte bajo de la direccion, o el valor
	ld a,(04102h)		;db77   ; la fila es el byte alto
	or 040h		;db7a   ; bit 6: escribir
	ld h,a			;db7c
	out (099h),a		;db7d   ; y el byte alto, o el numero de registro
	ei			;db7f
	ld b,008h		;db80
pinta_letra_vram:
	ld a,(de)			;db82
	out (098h),a		;db83   ; ocho lineas
	inc de			;db85
	djnz pinta_letra_vram		;db86   ; 8 veces
	call color_de_letra_vram		;db88   ; y su color
	jr avanza_cursor		;db8b
pinta_letra_bufer:
	push hl			;db8d
	ld a,(04103h)		;db8e   ; columna del cursor
	ld e,a			;db91
	ld a,(04102h)		;db92   ; fila del cursor
	rlca			;db95
	rlca			;db96
	rlca			;db97
	call direccion		;db98   ; HL, su sitio en el bufer
	ld a,(0d3d6h)		;db9b   ; anchoBufer
	ld e,a			;db9e
	ld d,000h		;db9f
	pop ix		;dba1
	ld b,008h		;dba3
pinta_letra_linea:
	ld a,(ix+000h)		;dba5   ; una linea
	nop			;dba8
	ld (hl),a			;dba9
	inc ix		;dbaa
	add hl,de			;dbac   ; a la linea de abajo
	djnz pinta_letra_linea		;dbad   ; 8 veces
	call color_de_letra_bufer		;dbaf   ; y su color
avanza_cursor:
	ld a,(04103h)		;dbb2   ; columna del cursor
	inc a			;dbb5
	ld hl,0d3d6h		;dbb6   ; pasa de la ultima columna?
	cp (hl)			;dbb9
	jr c,pone_columna		;dbba   ; no
linea_nueva:
	xor a			;dbbc
	ld (04103h),a		;dbbd   ; a columna del cursor
	ld a,(04102h)		;dbc0   ; fila del cursor
	inc a			;dbc3
	cp 018h		;dbc4
	jr c,pone_fila		;dbc6   ; no ha llegado abajo
	xor a			;dbc8   ; vuelve arriba del todo
pone_fila:
	ld (04102h),a		;dbc9   ; a fila del cursor
	ret			;dbcc
pone_columna:
	ld (04103h),a		;dbcd   ; a columna del cursor
	ret			;dbd0
atras:
	ld a,(04103h)		;dbd1   ; columna del cursor
	or a			;dbd4
	jr nz,atras_una		;dbd5   ; dentro de la linea
	ld a,(0d3d6h)		;dbd7   ; anchoBufer
	dec a			;dbda
	ld (04103h),a		;dbdb   ; a columna del cursor
	ld a,(04102h)		;dbde   ; fila del cursor
	or a			;dbe1
	jr nz,sube_una		;dbe2   ; hay linea encima
	ld a,017h		;dbe4   ; la ultima
	jr pone_fila		;dbe6
atras_una:
	dec a			;dbe8
	jr pone_columna		;dbe9
sube_una:
	dec a			;dbeb
	jr pone_fila		;dbec
tabulador:
	ld a,(04103h)		;dbee   ; columna del cursor
	or a			;dbf1
	ret z			;dbf2   ; si columna del cursor es 0
	ld b,a			;dbf3
	ld a,(0d3d4h)		;dbf4   ; anchoTab
	ld c,a			;dbf7
tabulador_salta:
	cp b			;dbf8
	jr nc,pone_columna		;dbf9   ; el siguiente multiplo
	add a,c			;dbfb
	ld hl,0d3d6h		;dbfc   ; anchoBufer
	cp (hl)			;dbff
	jr c,tabulador_salta		;dc00
	jr linea_nueva		;dc02   ; a linea_nueva
borra_letra:
	call atras		;dc04   ; atras
	ld a,020h		;dc07
	call pinta_letra		;dc09   ; un espacio encima
	jr atras		;dc0c   ; y atras otra vez

; ----------------------------------------------------------------------
; DATOS resto_DC0E: Un byte suelto
;   0xdc0e..0xdc0f  (1 bytes)
DATA_resto_DC0E:
	defb 084h	; dc0e
