; ==========================================================================
; THEXDER - MSX (Game Arts) - cartucho de 32 KB
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ----------------------------------------------------------------------
; DATOS cabecera: "AB" y la direccion de INIT, 0x4004. Los doce bytes que
;   otros cartuchos dedican a CALL, DEVICE y BASIC son aqui programa y texto
;   0x4000..0x4004  (4 bytes)
DATA_cabecera:
	defb 041h,042h,004h,040h	; 4000

; ======================================================================
; CODIGO 0x4004..0x4006  (2 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== ARRANQUE Y BUCLE PRINCIPAL =====
; ----------------------------------------------------------------------
init:		; INIT: la BIOS salta aqui al encender. Detras hay un saludo de los autores, y por eso salta
	jr $+83		;4004   ; por encima del saludo

; ----------------------------------------------------------------------
; DATOS saludo: " MADE BY WAO ISEE   SPECIAL THANKS - M.MIYAMOTO JEMINI JAN
;   LUNARIAN PAL PAC MOO ". Ninguna instruccion lo lee
;   0x4006..0x4057  (81 bytes)
DATA_saludo:
	defb 020h,04dh,041h,044h,045h,020h,042h,059h,020h,057h,041h,04fh,020h,049h,053h,045h,045h,020h,020h,020h,053h,050h,045h,043h,049h,041h,04ch	; 4006   MADE BY WAO ISEE   SPECIAL
	defb 020h,054h,048h,041h,04eh,04bh,053h,020h,02dh,020h,04dh,02eh,04dh,049h,059h,041h,04dh,04fh,054h,04fh,020h,04ah,045h,04dh,049h,04eh,049h	; 4021   THANKS - M.MIYAMOTO JEMINI
	defb 020h,04ah,041h,04eh,020h,020h,04ch,055h,04eh,041h,052h,049h,041h,04eh,020h,050h,041h,04ch,020h,050h,041h,043h,020h,04dh,04fh,04fh,020h	; 403c   JAN  LUNARIAN PAL PAC MOO 

; ======================================================================
; CODIGO 0x4057..0x4156  (255 bytes)
; ======================================================================


arranca:
	di			;4057   ; nada de interrupciones hasta tener el gancho puesto
	ld sp,0f280h		;4058   ; pila provisional, debajo de las variables
	ld a,0c3h		;405b   ; el codigo de JP
	ld (0fd9ah),a		;405d   ; H.KEYI: lo primero que hace la BIOS en cada interrupcion
	ld hl,04339h		;4060   ; la rutina de cada cuadro
	ld (0fd9bh),hl		;4063
	call pon_pagina_2		;4066   ; la segunda mitad del cartucho, a la vista en 0x8000
	call apaga_pantalla		;4069   ; a oscuras mientras se prepara
	di			;406c   ; el cambio de ranura la deja como estaba: por si acaso
	ld hl,0c000h		;406d   ; 13 KB de RAM a cero, de C000 a F37F
	ld de,0c001h		;4070   ; copiarse a si mismo desplazado un byte
	ld bc,0337fh		;4073
	ld (hl),000h		;4076   ; el cero que se repite
	ldir		;4078
	ld sp,hl			;407a   ; la pila buena: HL ha acabado en F37F
	call borra_pantalla		;407b   ; pantalla en blanco
	ld b,003h		;407e   ; tres textos: la barra de energia y las dos lineas del marcador
	ld hl,06728h		;4080   ; empieza por el primer texto
	call pinta_textos		;4083   ; los textos
partida_nueva:		; Aqui se vuelve tras GAME OVER
	call prepara_video		;4086   ; registros del VDP, letras y sprites
	call calla_todo		;4089   ; calla la musica
	call calla_voces		;408c   ; y todas las voces
	call portada		;408f   ; la portada; vuelve al pulsar el disparo
	call carga_nivel		;4092   ; carga el nivel que diga F2D8
	ld hl,0e320h		;4095   ; las 42 fichas de enemigos empiezan en E320
	ld (0f2c2h),hl		;4098   ; el laser empezara a buscar por la primera
	ld hl,00004h		;409b   ; columna 4 del plano
	ld (0f2b1h),hl		;409e   ; columna de la izquierda de la pantalla
	ld a,002h		;40a1   ; fila 2
	ld (0f2b3h),a		;40a3   ; fila de arriba de la pantalla
	ld hl,00064h		;40a6   ; energia de salida: 100
	ld (0f2d4h),hl		;40a9   ; la energia
	ld hl,0f281h		;40ac   ; las marcas de la partida: bit 1, se acabo; bit 6, los diez niveles; bit 7, boton suelto
	res 1,(hl)		;40af   ; nadie ha muerto todavia
vuelta:		; Una vuelta del juego dura cuatro interrupciones: 15 por segundo
	call con_interrupcion		;40b1   ; que pueda entrar la interrupcion
	ld hl,0f29ah		;40b4   ; interrupciones que van en esta vuelta
	ld a,(hl)			;40b7   ; cuantas han pasado
	cp 004h		;40b8   ; hacen falta cuatro
	jr c,vuelta		;40ba
	ld (hl),000h		;40bc   ; y a contar otra vez
	ld a,(0f2ddh)		;40be   ; con el escudo puesto se gasta tiempo de escudo
	or a			;40c1
	jr z,vuelta_sigue		;40c2
	call escudo_con_el_tiempo		;40c4
vuelta_sigue:
	ld hl,0f299h		;40c7   ; marca para que los enemigos se pinten una sola vez por vuelta
	res 0,(hl)		;40ca
	call mueve_fichas		;40cc   ; mueve a Thexder, el laser y los enemigos
	call pinta_zona		;40cf   ; la zona de juego, a la pantalla
	call mira_golpes		;40d2   ; lo que toca a Thexder le quita energia
	call mira_final		;40d5   ; ha llegado al final del nivel?
	ld a,(0f2deh)		;40d8   ; lo que hay que sumar o quitar a la energia en esta vuelta
	call cambia_energia		;40db   ; se aplica y se pinta la barra
	ld (0f2deh),a		;40de   ; cero: ya esta apuntado
	ld hl,0f2cah		;40e1   ; la cuenta de vueltas del juego
	inc (hl)			;40e4   ; la cuenta de vueltas marca el ritmo de los enemigos
	call pausa		;40e5   ; STOP para el juego
	ld a,(0f281h)		;40e8   ; las marcas de la partida: bit 1, se acabo; bit 6, los diez niveles; bit 7, boton suelto
	bit 1,a		;40eb   ; bit 1: se acabo la energia, o ESC y Q
	jp nz,muere		;40ed   ; explosion y GAME OVER
	jr vuelta		;40f0
pausa:		; STOP detiene el juego y otro STOP lo sigue
	ld hl,0f29eh		;40f2   ; STOP: bit 4, pulsado; bit 0, sin atender
	bit 0,(hl)		;40f5   ; se acaba de pulsar STOP?
	ret z			;40f7   ; no hay pausa
pausa_suelta:
	bit 4,(hl)		;40f8   ; espera a que se suelte STOP
	jr nz,pausa_suelta		;40fa
	res 0,(hl)		;40fc   ; pulsacion atendida
pausa_espera:
	push hl			;40fe
	ld hl,0f2e9h		;40ff   ; si se ha usado el truco
	bit 0,(hl)		;4102   ; el truco solo vale una vez por partida
	jr nz,pausa_mira		;4104
	call clave_wao		;4106   ; W, A, O y SELECT a la vez?
	bit 0,(hl)		;4109   ; lo ha apuntado?
	jr z,pausa_mira		;410b
	ld b,005h		;410d   ; cinco veces
regala_energia:
	push bc			;410f
	ld a,064h		;4110   ; 100 de energia cada vez, sin pasar del tope
	call cambia_energia		;4112   ; a la barra
	pop bc			;4115
	djnz regala_energia		;4116
pausa_mira:
	pop hl			;4118
	bit 0,(hl)		;4119   ; otro STOP?
	jr z,pausa_espera		;411b   ; sigue parado
	res 0,(hl)		;411d
	ld hl,0f281h		;411f   ; las marcas de la partida: bit 1, se acabo; bit 6, los diez niveles; bit 7, boton suelto
	res 1,(hl)		;4122   ; si se pulso ESC con Q en la pausa, no cuenta
	ret			;4124
haz_tablas_de_filas:		; Multiplicar por 36 y por 120, ya hecho
	ld bc,0ee00h		;4125   ; donde empieza cada fila de la zona de juego
	ld hl,00000h		;4128
	ld de,00024h		;412b   ; 36 letras por fila
	ld a,015h		;412e   ; 21 filas
	call haz_tabla		;4130
	ld bc,0ee2ah		;4133   ; donde empieza cada fila del plano
	ld hl,00000h		;4136
	ld de,00078h		;4139   ; 120 bytes por fila
	ld a,02ch		;413c   ; 44 filas
haz_tabla:
	ex af,af'			;413e
	ld a,l			;413f   ; una direccion por fila, el byte bajo primero
	ld (bc),a			;4140
	inc bc			;4141
	ld a,h			;4142
	ld (bc),a			;4143
	inc bc			;4144
	add hl,de			;4145   ; la fila siguiente
	ex af,af'			;4146
	dec a			;4147
	jr nz,haz_tabla		;4148
	ld hl,04156h		;414a   ; los cuatro sprites del escudo
	ld de,0eed0h		;414d   ; los sprites del escudo
	ld bc,00010h		;4150
	ldir		;4153   ; dieciseis bytes, de la ROM a la RAM
	ret			;4155

; ----------------------------------------------------------------------
; DATOS sprites_del_escudo: Cuatro sprites de Y, X, dibujo y color: arriba y
;   abajo, a los dos lados. La Y la pone 0x5674
;   0x4156..0x4166  (16 bytes)
DATA_sprites_del_escudo:
	defb 0ffh,074h,090h,00fh,0ffh,074h,098h,00fh,0ffh,084h,094h,00fh,0ffh,084h,09ch,00fh	; 4156  .t...t..........

; ======================================================================
; CODIGO 0x4166..0x47a4  (1598 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== DEL PLANO A LA PANTALLA =====
; ----------------------------------------------------------------------
despliega:		; El trozo de plano que se ve, de 2 bits por letra a un byte por letra
	bit 3,(ix+006h)		;4166   ; Thexder ha cambiado de figura?
	jr z,despliega_mira		;416a
	call marca_tercios		;416c   ; sus dibujos, en los tercios donde esta
	jr despliega_ya		;416f
despliega_mira:
	ld a,(0e315h)		;4171   ; lo que ha hecho Thexder en esta vuelta
	and 00ch		;4174   ; ha subido o bajado: puede haber cambiado de tercio
	jr z,despliega_ya		;4176
	call marca_tercios		;4178
despliega_ya:
	ld hl,(0f2b1h)		;417b   ; columna de la izquierda
	ld a,l			;417e
	srl h		;417f   ; entre cuatro: hay cuatro letras en cada byte
	rra			;4181
	srl h		;4182
	rra			;4184
	ld l,a			;4185
	push hl			;4186
	ld a,(0f2b3h)		;4187   ; fila de arriba de la pantalla
	add a,a			;418a   ; dos bytes por entrada en la tabla
	ld hl,0ee2ah		;418b   ; donde empieza esa fila en el plano
	ld e,a			;418e
	ld d,000h		;418f
	add hl,de			;4191
	ld e,(hl)			;4192
	inc hl			;4193
	ld d,(hl)			;4194
	pop hl			;4195
	add hl,de			;4196
	ld bc,0ce58h		;4197   ; el plano, en CE58
	add hl,bc			;419a
	ld de,0ead8h		;419b   ; la zona de juego desplegada
	exx			;419e
	ld b,015h		;419f   ; 21 filas
despliega_fila:
	exx			;41a1
	ld b,009h		;41a2   ; nueve bytes: 36 letras
despliega_byte:
	push bc			;41a4
	ld a,(hl)			;41a5
	ld c,a			;41a6
	and 0c0h		;41a7   ; la primera letra, en los dos bits altos
	rla			;41a9   ; tres giros la bajan a los bits 0 y 1
	rla			;41aa
	rla			;41ab
	ld b,a			;41ac
	ld (de),a			;41ad
	inc de			;41ae
	ld a,c			;41af
	and 030h		;41b0   ; la segunda
	rrca			;41b2
	rrca			;41b3
	rrca			;41b4
	rrca			;41b5
	ld (de),a			;41b6
	inc de			;41b7
	ld a,c			;41b8
	and 00ch		;41b9   ; la tercera
	rrca			;41bb
	rrca			;41bc
	ld (de),a			;41bd
	inc de			;41be
	ld a,c			;41bf
	and 003h		;41c0   ; la cuarta
	ld (de),a			;41c2
	inc de			;41c3
	inc hl			;41c4
	pop bc			;41c5
	djnz despliega_byte		;41c6
	ld bc,0006fh		;41c8   ; de una fila del plano a la siguiente
	add hl,bc			;41cb
	exx			;41cc
	djnz despliega_fila		;41cd
	ret			;41cf
marca_tercios:		; Los dibujos de Thexder se copian solo en los tercios de la pantalla que pisa
	ld a,(0e314h)		;41d0   ; su fila en la pantalla
	cp 00ah		;41d3   ; arriba: primer tercio y segundo
	jr c,tercios_arriba		;41d5
	cp 024h		;41d7
	jr nc,tercios_abajo		;41d9   ; abajo: segundo y tercero
	ld b,002h		;41db   ; en medio: basta con el segundo
	jr tercios_apunta		;41dd
tercios_arriba:
	ld b,003h		;41df
	jr tercios_apunta		;41e1
tercios_abajo:
	ld b,006h		;41e3
tercios_apunta:
	ld a,(0f2d0h)		;41e5   ; que tercios hay que refrescar; bit 7, esta explotando
	and 0f8h		;41e8   ; sin tocar el bit 7, que es que Thexder esta explotando
	or b			;41ea
	ld (0f2d0h),a		;41eb   ; que tercios hay que refrescar; bit 7, esta explotando
	ret			;41ee
pinta_zona:		; 21 filas de 31 letras, de la RAM a la tabla de nombres
	call sin_interrupcion		;41ef   ; que no entre la interrupcion en medio
	ld hl,03800h		;41f2   ; la tabla de nombres
	call 00053h		;41f5   ; BIOS SETWRT - Enables VDP to write
	ld bc,(00007h)		;41f8   ; el puerto de datos del VDP, segun la BIOS
	ld a,(0f2b1h)		;41fc   ; las letras que sobran por la izquierda
	and 003h		;41ff
	ld h,000h		;4201
	ld l,a			;4203
	ld de,0ead8h		;4204   ; la zona de juego desplegada
	add hl,de			;4207
	ld a,015h		;4208   ; 21 filas
pinta_fila:
	ex af,af'			;420a
	xor a			;420b   ; la primera columna, siempre vacia
	out (c),a		;420c
	inc hl			;420e
	ld de,0001fh		;420f   ; 31 letras
pinta_letra:
	outi		;4212   ; una letra
	dec de			;4214
	ld a,d			;4215
	or e			;4216
	jr nz,pinta_letra		;4217
	ld de,00004h		;4219   ; las que no se ven
	add hl,de			;421c
	ex af,af'			;421d
	dec a			;421e
	jr nz,pinta_fila		;421f
	call con_interrupcion		;4221   ; ya puede entrar la interrupcion
	ret			;4224
situa:		; Donde cae un objeto en la pantalla. Vuelve con acarreo si se sale por un lado
	res 5,(ix+001h)		;4225   ; de momento, fuera
	ld de,(0f2b1h)		;4229   ; columna de la izquierda de la pantalla
	call su_columna		;422d   ; su columna en el plano
	or a			;4230
	sbc hl,de		;4231   ; menos la de la izquierda de la pantalla
	jr c,situa_fuera		;4233   ; se ha quedado atras
	ld a,020h		;4235   ; mas de 32 columnas
	cp l			;4237
	jr c,situa_fuera		;4238
	xor a			;423a
	or h			;423b
	jr nz,situa_fuera		;423c
	ld (ix+003h),l		;423e   ; la columna en la pantalla
	ex de,hl			;4241
	ld a,(0f2b3h)		;4242   ; fila de arriba de la pantalla
	ld b,a			;4245
	ld a,(ix+014h)		;4246   ; su fila en el plano
	sub b			;4249
	jr c,situa_encima		;424a   ; por encima de la pantalla
	ld (ix+002h),a		;424c   ; su Y
	cp 015h		;424f   ; por debajo
	jr nc,situa_en_columna		;4251
	add a,a			;4253
	ld c,a			;4254
	ld b,000h		;4255
	ld hl,0ee00h		;4257   ; la tabla de filas
	add hl,bc			;425a
	ld c,(hl)			;425b
	inc hl			;425c
	ld b,(hl)			;425d
situa_direccion:
	ld hl,0ead8h		;425e   ; la zona de juego: 21 filas de 36 letras
	add hl,bc			;4261
	add hl,de			;4262
	ld a,(0f2b1h)		;4263   ; las letras que sobran por la izquierda
	and 003h		;4266
	ld d,000h		;4268
	ld e,a			;426a
	add hl,de			;426b
	set 5,(ix+001h)		;426c   ; dentro
	ld (0f2cdh),hl		;4270   ; su direccion en la zona de juego
situa_en_columna:
	or a			;4273   ; sin acarreo
	ret			;4274
situa_fuera:
	scf			;4275
	ret			;4276
situa_encima:
	inc a			;4277
	jr nz,situa_en_columna		;4278   ; una fila por encima todavia asoma
	ld bc,0ffdch		;427a   ; la fila anterior a la primera
	jr situa_direccion		;427d
borra_del_plano:		; Quita del plano las 2 x 2 letras de un enemigo
	ld c,001h		;427f   ; borrar
	jr cambia_el_plano		;4281
pon_en_el_plano:		; Marca en el plano las 2 x 2 letras de un enemigo: para todo lo demas es pared
	ld c,000h		;4283   ; marcar
cambia_el_plano:
	call busca_en_el_plano		;4285   ; donde esta en el plano
	jr marca_2x2		;4288
busca_en_el_plano:		; Byte del plano y letra dentro de el (0 a 3) de un objeto
	ld a,(ix+014h)		;428a   ; su fila
	add a,a			;428d   ; dos bytes por fila
	ld hl,0ee2ah		;428e   ; donde empieza cada fila del plano
	ld e,a			;4291
	ld d,000h		;4292
	add hl,de			;4294
	ld e,(hl)			;4295
	inc hl			;4296
	ld d,(hl)			;4297
	ld hl,0ce58h		;4298   ; el plano
	add hl,de			;429b
	ex de,hl			;429c
	call su_columna		;429d   ; su columna
	ld a,l			;42a0
	and 003h		;42a1   ; los dos bits bajos: que letra dentro del byte
	ld b,a			;42a3
	srl h		;42a4   ; y entre cuatro
	rr l		;42a6
	srl h		;42a8
	rr l		;42aa
	add hl,de			;42ac
	ld (0f2a1h),hl		;42ad   ; para quien borra despues
	ld (0f2a3h),a		;42b0   ; que letra dentro del byte
	ret			;42b3
marca_2x2:
	push hl			;42b4
	ld d,(hl)			;42b5
	inc hl			;42b6
	ld e,(hl)			;42b7
	bit 0,c		;42b8   ; marcar o borrar?
	jr nz,borra_2x2		;42ba
	ld hl,0f000h		;42bc   ; dos letras con un 3
	ld a,b			;42bf
	or a			;42c0
	jr z,marca_junta		;42c1
marca_corre:
	bit 7,c		;42c3   ; en la segunda fila la mascara ya esta hecha
	jr nz,marca_con_la_misma		;42c5
	srl h		;42c7   ; una letra a la derecha
	rr l		;42c9
	srl h		;42cb
	rr l		;42cd
	djnz marca_corre		;42cf
	jr marca_junta		;42d1
marca_con_la_misma:
	ld hl,(0f2a9h)		;42d3   ; un sitio de paso
marca_junta:
	ld b,a			;42d6
	ld a,d			;42d7
	or h			;42d8   ; se suma a lo que haya
	ld d,a			;42d9
	ld a,e			;42da
	or l			;42db
	ld e,a			;42dc
	jr marca_guarda		;42dd
borra_2x2:
	ld hl,00fffh		;42df   ; dos letras con un 0
	ld a,b			;42e2
	or a			;42e3
	jr z,borra_junta		;42e4
borra_corre:
	bit 7,c		;42e6
	jr nz,borra_con_la_misma		;42e8
	scf			;42ea   ; que entren unos por la izquierda
	rr h		;42eb
	rr l		;42ed
	scf			;42ef
	rr h		;42f0   ; otra vez: son dos bits por letra
	rr l		;42f2
	djnz borra_corre		;42f4
	jr borra_junta		;42f6
borra_con_la_misma:
	ld hl,(0f2a9h)		;42f8   ; un sitio de paso
borra_junta:
	ld b,a			;42fb
	ld a,d			;42fc
	and h			;42fd   ; deja solo lo de alrededor
	ld d,a			;42fe
	ld a,e			;42ff
	and l			;4300
	ld e,a			;4301
marca_guarda:
	ld (0f2a9h),hl		;4302   ; la mascara, para la segunda fila
	pop hl			;4305
	ld (hl),d			;4306
	inc hl			;4307
	ld (hl),e			;4308
	dec hl			;4309
	bit 7,c		;430a
	ret nz			;430c   ; ya van las dos
	ld de,00078h		;430d   ; la fila de abajo
	add hl,de			;4310
	set 7,c		;4311   ; en la segunda no hay que preparar la mascara
	jp marca_2x2		;4313   ; en el plano
pon_pagina_2:		; La ranura del cartucho, tambien en 0x8000-0xBFFF
	di			;4316
	call 00138h		;4317   ; BIOS RSLREG - Reads the primary slot register | que ranura hay en cada pagina
	rrca			;431a   ; la de la pagina 1, donde esta el cartucho
	rrca			;431b
	and 003h		;431c
	ld c,a			;431e
	ld b,000h		;431f
	ld hl,0fcc1h		;4321   ; EXPTBL: esta ampliada?
	add hl,bc			;4324
	or (hl)			;4325
	jp p,pon_pagina_2_ya		;4326   ; no lo esta
	ld c,a			;4329
	inc hl			;432a   ; SLTTBL esta cuatro bytes mas alla
	inc hl			;432b
	inc hl			;432c
	inc hl			;432d
	ld a,(hl)			;432e
	and 00ch		;432f   ; la subranura de la pagina 1
	or c			;4331
pon_pagina_2_ya:
	ld hl,08000h		;4332   ; la pagina 2
	call 00024h		;4335   ; BIOS ENASLT - Switches to specified slot and page definitively
	ret			;4338

; ----------------------------------------------------------------------
; ===== LA INTERRUPCION =====
; ----------------------------------------------------------------------
interrupcion:		; Cada cuadro, desde H.KEYI
	pop af			;4339   ; tira la vuelta a la BIOS: de aqui se sale con los registros que ella guardo
	call 0013eh		;433a   ; BIOS RDVDP - Reads VDP status register | lee el estado del VDP para que la pueda haber otra vez
	call sin_interrupcion		;433d   ; sin mas interrupciones mientras se escribe en la VRAM
	ld a,(0f2ach)		;4340   ; copia del registro 1 y permiso para la interrupcion
	bit 2,a		;4343   ; bit 2: el juego esta usando la VRAM
	jp nz,interrupcion_musica		;4345   ; entonces, solo la musica
	ld a,(0f29bh)		;4348   ; un cuadro si y otro no
	and 001h		;434b
	jr z,pon_sprites		;434d
	ld a,(0f298h)		;434f   ; el color de las explosiones
	inc a			;4352
	and 00fh		;4353   ; de 2 a 15
	cp 002h		;4355
	jr nc,parpadeo_pon		;4357   ; ni transparente ni negro
	ld a,002h		;4359
parpadeo_pon:
	ld (0f298h),a		;435b   ; el color que va cambiando
	ld hl,0e865h		;435e   ; el color de los 13 sprites
	ld de,00020h		;4361
	ld b,00dh		;4364
parpadeo_uno:
	ld (hl),a			;4366
	add hl,de			;4367
	djnz parpadeo_uno		;4368
pon_sprites:
	ld hl,03b00h		;436a   ; la tabla de sprites
	call 00053h		;436d   ; BIOS SETWRT - Enables VDP to write
	ld hl,0f29bh		;4370   ; cuenta de cuadros
	inc (hl)			;4373
	bit 0,(hl)		;4374   ; un cuadro en un orden y otro al reves: si hay mas de cuatro por linea, parpadean en vez de faltar
	jr z,pon_sprites_al_reves		;4376
	ld ix,0e860h		;4378   ; del primero al ultimo: explosiones y laser
	ld de,00020h		;437c
pon_sprites_todos:
	ld bc,(00007h)		;437f   ; el puerto de datos del VDP
	ld b,00dh		;4383   ; trece fichas
pon_sprite:
	ld a,(ix+001h)		;4385   ; sus marcas
	bit 7,a		;4388   ; esta en marcha?
	jr z,pon_sprite_otro		;438a
	bit 6,a		;438c   ; es de letras, no de sprite
	jr nz,pon_sprite_otro		;438e
	ld a,(ix+002h)		;4390   ; su Y
	dec a			;4393   ; el VDP la pinta una linea mas abajo
	cp 0d0h		;4394   ; D0 cerraria la lista
	jr z,pon_sprite_otro		;4396
	out (c),a		;4398
	ld a,(ix+003h)		;439a   ; su X
	push af			;439d
	out (c),a		;439e
	pop af			;43a0
	ld a,(ix+004h)		;43a1   ; su dibujo
	push af			;43a4
	out (c),a		;43a5
	pop af			;43a7
	ld a,(ix+005h)		;43a8   ; su color
	exx			;43ab   ; da tiempo al VDP
	exx			;43ac
	out (c),a		;43ad
pon_sprite_otro:
	add ix,de		;43af
	djnz pon_sprite		;43b1
	ld hl,0f29bh		;43b3   ; cuenta de cuadros
	bit 0,(hl)		;43b6   ; el escudo, detras
	call nz,pon_escudo		;43b8
	jr interrupcion_resto		;43bb
pon_sprites_al_reves:
	ld ix,0e9e0h		;43bd   ; empieza por el ultimo
	ld de,0ffe0h		;43c1   ; hacia atras
	call pon_escudo		;43c4   ; el escudo, delante
	jr pon_sprites_todos		;43c7
pon_escudo:
	ld hl,0eed0h		;43c9   ; los cuatro sprites del escudo
	ld a,(hl)			;43cc
	inc a			;43cd   ; FF: no hay escudo
	ret z			;43ce
	ld b,014h		;43cf   ; veinte bytes, de dos en dos con una pausa
pon_escudo_byte:
	outi		;43d1   ; Y, X, dibujo y color
	push af			;43d3   ; da tiempo al VDP
	outi		;43d4
	pop af			;43d6
	outi		;43d7
	push af			;43d9
	outi		;43da
	pop af			;43dc
	djnz pon_escudo_byte		;43dd
	ret			;43df
interrupcion_resto:
	ld a,0d0h		;43e0   ; cierra la lista de sprites
	out (c),a		;43e2
	call sube_figura		;43e4   ; la figura de Thexder, si ha cambiado
	call mira_stop		;43e7   ; STOP, y ESC con Q
	ld a,(0f2ach)		;43ea   ; copia del registro 1 y permiso para la interrupcion
	bit 0,a		;43ed
	jr nz,interrupcion_musica		;43ef   ; salta a la instruccion siguiente: no hace nada
interrupcion_musica:
	call musica		;43f1   ; un paso de musica
	ld hl,0f29ah		;43f4   ; una mas
	inc (hl)			;43f7
	call con_interrupcion		;43f8   ; vuelve a dejar pasar las interrupciones
	pop ix		;43fb   ; los registros, en el orden en que los guardo la BIOS
	pop iy		;43fd
	pop af			;43ff
	pop bc			;4400
	pop de			;4401
	pop hl			;4402
	ex af,af'			;4403   ; y los otros
	exx			;4404
	pop af			;4405
	pop bc			;4406
	pop de			;4407
	pop hl			;4408
	ei			;4409
	ret			;440a   ; al sitio donde se corto el juego
mira_stop:
	ld a,007h		;440b   ; fila 7: STOP, ESC y SELECT
	call 00141h		;440d   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	ld c,a			;4410
	ld a,(0f29eh)		;4411   ; STOP: bit 4, pulsado; bit 0, sin atender
	bit 4,c		;4414   ; STOP
	jr nz,stop_suelto		;4416
	bit 4,a		;4418   ; ya estaba pulsado: no cuenta otra vez
	ret nz			;441a
	bit 4,c		;441b
	jr nz,mira_abandona		;441d
	set 4,a		;441f   ; bit 4: sigue pulsado
	set 0,a		;4421   ; bit 0: se acaba de pulsar
mira_abandona:
	ld (0f29eh),a		;4423   ; STOP: bit 4, pulsado; bit 0, sin atender
	bit 2,c		;4426   ; ESC
	ret nz			;4428
	ld a,004h		;4429   ; fila 4
	call 00141h		;442b   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 6,a		;442e   ; Q
	ret nz			;4430
	ld hl,0f281h		;4431   ; las marcas de la partida: bit 1, se acabo; bit 6, los diez niveles; bit 7, boton suelto
	set 1,(hl)		;4434   ; con las dos, fin de la partida
	ret			;4436
stop_suelto:
	res 4,a		;4437
	jr mira_abandona		;4439

; ----------------------------------------------------------------------
; ===== THEXDER Y LOS ENEMIGOS, EN LETRAS =====
; ----------------------------------------------------------------------
pinta_objetos:		; Sobre la zona de juego desplegada
	ld ix,0e300h		;443b   ; empieza por Thexder
pinta_objeto:
	ld a,(ix+000h)		;443f   ; su clase
	cp 008h		;4442   ; la primera explosion: ya no hay mas de letras
	ret z			;4444
	ld a,(ix+001h)		;4445   ; sus marcas
	and 0e0h		;4448   ; en marcha, de letras y dentro de la pantalla
	cp 0e0h		;444a
	jr nz,pinta_objeto_otro		;444c
	ld l,(ix+017h)		;444e   ; donde cae
	ld h,(ix+018h)		;4451   ; donde cae, la parte alta
	ld a,(ix+016h)		;4454   ; alto y ancho, media cifra cada uno
	ld c,a			;4457
	and 00fh		;4458   ; el ancho
	jr z,pinta_objeto_otro		;445a
	ld b,a			;445c
	ld a,c			;445d
	srl a		;445e   ; el alto
	srl a		;4460
	srl a		;4462
	srl a		;4464
	jr z,pinta_objeto_otro		;4466
	ld c,a			;4468
	ld a,(ix+01fh)		;4469   ; sus puntos, y si va disfrazado
	bit 4,a		;446c   ; disfrazado de pared?
	jr z,pinta_su_dibujo		;446e
	exx			;4470
	ex de,hl			;4471
	ld b,000h		;4472
	ld c,02ah		;4474   ; el tipo 2A es el trozo de pared
	ld hl,0eea0h		;4476   ; desde que letra estan los dibujos de cada tipo
	add hl,bc			;4479
	ld a,(hl)			;447a
	ex de,hl			;447b
	exx			;447c
	ld (ix+004h),a		;447d   ; se pinta como pared
pinta_su_dibujo:
	ld a,(ix+004h)		;4480
pinta_objeto_fila:
	push hl			;4483
	ld d,b			;4484
pinta_objeto_letra:
	ld (hl),a			;4485   ; letras seguidas
	inc a			;4486
	inc hl			;4487
	djnz pinta_objeto_letra		;4488
	ld b,d			;448a
	pop hl			;448b
	ld de,00024h		;448c   ; la fila de abajo
	add hl,de			;448f
	dec c			;4490
	jr nz,pinta_objeto_fila		;4491
pinta_objeto_otro:
	ld de,00020h		;4493   ; 32 bytes por ficha
	add ix,de		;4496
	jp pinta_objeto		;4498
sube_figura:		; La figura de Thexder va siempre en las letras 04 a 0F: al cambiar, se copian sus dibujos y colores
	ld a,(0f2d0h)		;449b   ; que tercios hay que refrescar; bit 7, esta explotando
	bit 7,a		;449e   ; esta explotando: no
	ret nz			;44a0
	and 007h		;44a1   ; algun tercio pendiente?
	ret z			;44a3
	ld a,(0f2b4h)		;44a4   ; la figura
	add a,a			;44a7
	ld hl,0548bh		;44a8   ; donde esta cada una
	ld d,000h		;44ab
	ld e,a			;44ad
	add hl,de			;44ae
	ld e,(hl)			;44af
	inc hl			;44b0
	ld d,(hl)			;44b1
	ld bc,(00007h)		;44b2
	ld hl,00820h		;44b6   ; letra 04 del segundo tercio
	call sube_figura_a		;44b9
	ld a,(0f2d0h)		;44bc   ; que tercios hay que refrescar; bit 7, esta explotando
	ld b,a			;44bf   ; y los otros que toquen
	and 080h		;44c0
	ld (0f2d0h),a		;44c2   ; que tercios hay que refrescar; bit 7, esta explotando
	bit 0,b		;44c5   ; el primero
	jr nz,sube_al_primero		;44c7
	bit 2,b		;44c9   ; el tercero
	jr nz,sube_al_tercero		;44cb
	ret			;44cd
sube_al_primero:
	ex de,hl			;44ce
	ld hl,00020h		;44cf   ; letra 04 del primer tercio
	jr sube_figura_a		;44d2
sube_al_tercero:
	ex de,hl			;44d4
	ld hl,01020h		;44d5   ; letra 04 del tercer tercio
	jr sube_figura_a		;44d8
sube_figura_a:
	call 00053h		;44da   ; BIOS SETWRT - Enables VDP to write
	ex de,hl			;44dd
	push hl			;44de
	ld a,(0f2c6h)		;44df   ; 72 bytes el avion, 96 el robot
sube_dibujos:
	outi		;44e2
	dec a			;44e4
	jr nz,sube_dibujos		;44e5
	push hl			;44e7
	ld hl,02000h		;44e8   ; los colores estan 0x2000 mas alla
	add hl,de			;44eb
	call 00053h		;44ec   ; BIOS SETWRT - Enables VDP to write
	pop hl			;44ef
	ld a,(0f2b4h)		;44f0   ; la figura de Thexder
	cp 006h		;44f3   ; el avion hacia abajo tiene los suyos aparte
	jr nz,sube_mira_colores		;44f5
	ld hl,0ea48h		;44f7   ; los colores del avion hacia abajo
	jr sube_colores		;44fa
sube_mira_colores:
	exx			;44fc
	ld hl,054c5h		;44fd   ; estas figuras llevan sus colores detras
	ld bc,0000fh		;4500
	cpir		;4503
	exx			;4505
	jr z,sube_colores		;4506
	ld a,(0f2c6h)		;4508   ; las que miran al otro lado usan los de la figura anterior, tambien al reves
	neg		;450b
	ld e,a			;450d
	ld d,0ffh		;450e
	add hl,de			;4510
	add hl,de			;4511
	cp 0b8h		;4512   ; 72 bytes, tres filas
	jr z,sube_tres		;4514
	ld a,004h		;4516   ; el robot, cuatro
	jr sube_colores_espejo		;4518
sube_tres:
	ld a,003h		;451a
sube_colores_espejo:
	ld de,00010h		;451c   ; de derecha a izquierda: la tercera letra...
	add hl,de			;451f
	ld b,008h		;4520
sube_color_3:
	outi		;4522   ; ocho lineas
	jr nz,sube_color_3		;4524
	or a			;4526
	sbc hl,de		;4527   ; vuelve atras
	ld b,008h		;4529
sube_color_2:
	outi		;452b   ; ...la segunda
	jr nz,sube_color_2		;452d
	or a			;452f
	sbc hl,de		;4530
	ld b,008h		;4532
sube_color_1:
	outi		;4534   ; ...y la primera
	jr nz,sube_color_1		;4536
	add hl,de			;4538   ; la fila siguiente
	dec a			;4539
	jr nz,sube_colores_espejo		;453a
	pop hl			;453c
	ret			;453d
sube_colores:
	ld a,(0f2c6h)		;453e   ; bytes de la figura: 72 o 96
	ld b,a			;4541
sube_colores_byte:
	outi		;4542
	jr nz,sube_colores_byte		;4544
	pop hl			;4546
	ret			;4547

; ----------------------------------------------------------------------
; ===== UTILIDADES =====
; ----------------------------------------------------------------------
borra_fichas:		; Todas menos la de Thexder
	ld hl,0e320h		;4548   ; la primera ficha de enemigo
	ld de,0e321h		;454b   ; la primera ficha de enemigo, un byte mas alla
	ld bc,006dfh		;454e
	jr borra_fichas_ya		;4551
borra_todo:
	ld hl,0e300h		;4553   ; la ficha de Thexder: su clase
	ld de,0e301h		;4556   ; 1792 bytes
	ld bc,006ffh		;4559
borra_fichas_ya:
	ld (hl),000h		;455c
	ldir		;455e
para_fichas:		; Las 56 fichas, libres y sin marcas
	ld b,038h		;4560   ; 56 fichas
	ld hl,0e320h		;4562   ; la de Thexder no
	ld de,0001fh		;4565
para_ficha:
	ld (hl),000h		;4568   ; sin clase
	inc hl			;456a
	ld (hl),000h		;456b   ; sin marcas
	add hl,de			;456d
	djnz para_ficha		;456e
	ld a,0d0h		;4570   ; D0: la lista de sprites, vacia
	ld hl,03b00h		;4572   ; la tabla de sprites
	ld bc,00080h		;4575
	call llena_vram		;4578   ; todas iguales
	xor a			;457b
	ld (0e305h),a		;457c   ; su color: a cero
	ret			;457f
borra_pantalla:
	xor a			;4580
	ld hl,03800h		;4581   ; toda la tabla de nombres
	ld bc,00300h		;4584
	jp llena_vram		;4587   ; todas iguales
borra_zona:		; Las 21 filas de la zona de juego: el marcador se queda
	ld hl,03800h		;458a
	ld bc,002a0h		;458d
	xor a			;4590
	jp llena_vram		;4591   ; todas iguales
espera:		; Un rato por cada unidad de E
	push af			;4594
	push de			;4595
	ld de,01388h		;4596   ; 5000 vueltas
espera_vuelta:
	dec de			;4599   ; cuenta hasta cero
	ld a,e			;459a
	or d			;459b
	jr nz,espera_vuelta		;459c
	pop de			;459e
	pop af			;459f
	dec e			;45a0   ; E veces
	jr nz,espera		;45a1
	ret			;45a3
lee_mando:		; Cursores, espacio y SHIFT, o la palanca y los dos botones de cualquiera de los puertos
	call sin_interrupcion		;45a4   ; que la BIOS no toque el PSG a la vez
	ld a,00fh		;45a7
	ld e,08fh		;45a9   ; puerto 1
	call 00093h		;45ab   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,00eh		;45ae
	call 00096h		;45b0   ; BIOS RDPSG - Reads value from PSG-register | palanca y botones
	ld l,a			;45b3
	ld a,00fh		;45b4
	ld e,0cfh		;45b6   ; puerto 2
	call 00093h		;45b8   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,00eh		;45bb
	call 00096h		;45bd   ; BIOS RDPSG - Reads value from PSG-register
	and l			;45c0   ; vale lo que se pulse en cualquiera
	ld l,a			;45c1
	ld a,006h		;45c2   ; fila 6
	call 00141h		;45c4   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 0,a		;45c7   ; SHIFT: boton B
	jr nz,mando_fila_8		;45c9
	res 5,l		;45cb
mando_fila_8:
	ld a,008h		;45cd   ; fila 8: cursores y espacio
	call 00141h		;45cf   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 0,a		;45d2   ; espacio: boton A
	jr nz,mando_arriba		;45d4
	res 4,l		;45d6
mando_arriba:
	bit 5,a		;45d8
	jr nz,mando_abajo		;45da
	res 0,l		;45dc
mando_abajo:
	bit 6,a		;45de
	jr nz,mando_izquierda		;45e0
	res 1,l		;45e2
mando_izquierda:
	bit 4,a		;45e4
	jr nz,mando_derecha		;45e6
	res 2,l		;45e8
mando_derecha:
	bit 7,a		;45ea
	jr nz,mando_direccion		;45ec
	res 3,l		;45ee
mando_direccion:
	ld a,004h		;45f0   ; 4: en el centro
	bit 0,l		;45f2
	jr nz,mando_resta_abajo		;45f4
	add a,001h		;45f6   ; arriba suma uno
mando_resta_abajo:
	bit 1,l		;45f8
	jr nz,mando_suma_derecha		;45fa
	sub 001h		;45fc   ; abajo resta uno
mando_suma_derecha:
	bit 3,l		;45fe
	jr nz,mando_resta_izquierda		;4600
	add a,003h		;4602   ; derecha suma tres
mando_resta_izquierda:
	bit 2,l		;4604
	jr nz,mando_guarda		;4606
	sub 003h		;4608   ; izquierda resta tres
mando_guarda:
	ld (0f297h),a		;460a   ; de 0 (abajo a la izquierda) a 8 (arriba a la derecha)
	ld a,l			;460d
	ld (0f280h),a		;460e   ; los botones y direcciones, a 0 lo pulsado
	jp con_interrupcion		;4611   ; ya puede entrar la interrupcion
pinta_dos_cifras:
	ld c,0ffh		;4614
	ld b,00ah		;4616   ; de diez en diez
dos_cifras_resta:
	sub b			;4618
	inc c			;4619
	jr nc,dos_cifras_resta		;461a
	add a,b			;461c
	ld b,a			;461d
	ld a,030h		;461e   ; la cifra 0
	add a,c			;4620
	call escribe_vram		;4621   ; las decenas
	inc hl			;4624
	ld a,030h		;4625
	add a,b			;4627   ; las unidades
	jr escribe_vram		;4628
sin_interrupcion:		; El registro 1 del VDP sin el bit 5
	push af			;462a
	push bc			;462b
	ld a,(0f2ach)		;462c   ; copia del registro 1 y permiso para la interrupcion
	and 040h		;462f   ; conserva pantalla apagada o encendida
	ld b,082h		;4631   ; pantalla apagada, sin interrupcion y sprites de 16 x 16
	or b			;4633
	ld b,a			;4634
	ld c,001h		;4635
pon_registro_1:
	call 00047h		;4637   ; BIOS WRTVDP - Writes data in the VDP-register
	pop bc			;463a
	pop af			;463b
	ret			;463c
con_interrupcion:
	push af			;463d
	push bc			;463e
	ld a,(0f2ach)		;463f   ; copia del registro 1 y permiso para la interrupcion
	and 040h		;4642
	ld b,0a2h		;4644   ; lo mismo con la interrupcion
	or b			;4646
	ld b,a			;4647
	ld c,001h		;4648
	jr pon_registro_1		;464a
apaga_pantalla:
	ld a,(0f2ach)		;464c   ; copia del registro 1 y permiso para la interrupcion
	res 6,a		;464f   ; y que las otras dos lo sepan
	ld (0f2ach),a		;4651   ; copia del registro 1 y permiso para la interrupcion
	jp 00041h		;4654   ; BIOS DISSCR - Inhibits the screen display
enciende_pantalla:
	ld a,(0f2ach)		;4657   ; copia del registro 1 y permiso para la interrupcion
	set 6,a		;465a
	ld (0f2ach),a		;465c   ; copia del registro 1 y permiso para la interrupcion
	jp 00044h		;465f   ; BIOS ENASCR - Displays the screen
lee_vram:		; Nadie la llama
	call sin_interrupcion		;4662   ; que la interrupcion no toque el VDP mientras tanto
	call 0004ah		;4665   ; BIOS RDVRM - Reads the content of VRAM | un byte de la VRAM
	jr con_interrupcion		;4668
escribe_vram:		; Un byte, con la interrupcion cerrada
	call sin_interrupcion		;466a   ; que la interrupcion no toque el VDP mientras tanto
	call 0004dh		;466d   ; BIOS WRTVRM - Writes data in VRAM
	jr con_interrupcion		;4670
llena_vram:
	call sin_interrupcion		;4672   ; que la interrupcion no toque el VDP mientras tanto
	call 00056h		;4675   ; BIOS FILVRM - Fills VRAM with value
	jr con_interrupcion		;4678
ram_a_vram:
	call sin_interrupcion		;467a   ; que la interrupcion no toque el VDP mientras tanto
	call 0005ch		;467d   ; BIOS LDIRVM - Block transfers to VRAM from memory
	jr con_interrupcion		;4680
divide:		; HL entre DE: el cociente en HL y el resto en DE. Con DE = 0, cero y acarreo
	ld a,d			;4682   ; entre cero?
	or e			;4683
	jr nz,divide_ya		;4684
	ld h,d			;4686
	ld l,d			;4687
	scf			;4688   ; avisa
	ret			;4689
divide_ya:
	ld a,h			;468a   ; primero el byte alto
	ld b,l			;468b
	ld hl,00000h		;468c
	call divide_byte		;468f   ; ocho bits
	ld c,a			;4692
	ld a,b			;4693   ; luego el bajo
	call divide_byte		;4694   ; ocho bits
	ex de,hl			;4697
	ld h,c			;4698
	ld l,a			;4699
	ret			;469a
divide_byte:		; Ocho veces lo mismo, sin bucle
	add a,a			;469b   ; un bit mas del dividendo
	adc hl,hl		;469c
	inc a			;469e
	sbc hl,de		;469f   ; cabe?
	jr nc,divide_bit_6		;46a1   ; si
	add hl,de			;46a3   ; no: deshace la resta
	dec a			;46a4
divide_bit_6:
	add a,a			;46a5
	adc hl,hl		;46a6
	inc a			;46a8   ; lo mismo con el bit 6
	sbc hl,de		;46a9
	jr nc,divide_bit_5		;46ab
	add hl,de			;46ad
	dec a			;46ae
divide_bit_5:
	add a,a			;46af
	adc hl,hl		;46b0
	inc a			;46b2   ; con el 5
	sbc hl,de		;46b3
	jr nc,divide_bit_4		;46b5
	add hl,de			;46b7
	dec a			;46b8
divide_bit_4:
	add a,a			;46b9
	adc hl,hl		;46ba
	inc a			;46bc   ; con el 4
	sbc hl,de		;46bd
	jr nc,divide_bit_3		;46bf
	add hl,de			;46c1
	dec a			;46c2
divide_bit_3:
	add a,a			;46c3
	adc hl,hl		;46c4
	inc a			;46c6   ; con el 3
	sbc hl,de		;46c7
	jr nc,divide_bit_2		;46c9
	add hl,de			;46cb
	dec a			;46cc
divide_bit_2:
	add a,a			;46cd
	adc hl,hl		;46ce
	inc a			;46d0   ; con el 2
	sbc hl,de		;46d1
	jr nc,divide_bit_1		;46d3
	add hl,de			;46d5
	dec a			;46d6
divide_bit_1:
	add a,a			;46d7
	adc hl,hl		;46d8
	inc a			;46da   ; con el 1
	sbc hl,de		;46db
	jr nc,divide_bit_0		;46dd
	add hl,de			;46df
	dec a			;46e0
divide_bit_0:
	add a,a			;46e1
	adc hl,hl		;46e2
	inc a			;46e4   ; y con el 0
	sbc hl,de		;46e5
	jr nc,divide_fin		;46e7
	add hl,de			;46e9
	dec a			;46ea
divide_fin:
	ret			;46eb

; ----------------------------------------------------------------------
; ===== CARGA DE UN NIVEL =====
; ----------------------------------------------------------------------
carga_nivel:
	call para_fichas		;46ec   ; ninguna ficha en marcha
	xor a			;46ef
	ld (0f2eah),a		;46f0   ; en este nivel aun no se ha usado el escudo
	ld hl,0e332h		;46f3   ; la columna de la primera ficha
	ld (hl),0f4h		;46f6   ; F4: se queda como la columna de la primera ficha; luego se borra
	call carga_suelos		;46f8   ; las tres letras del suelo y la pared
	ld a,(0f2d8h)		;46fb   ; el nivel, de 0 a 9
	add a,a			;46fe   ; diez bytes por nivel
	ld b,a			;46ff
	add a,a			;4700
	add a,a			;4701
	add a,b			;4702
	ld hl,04825h		;4703   ; la cabecera del nivel
	ld d,000h		;4706
	ld e,a			;4708
	add hl,de			;4709
	ld e,(hl)			;470a
	inc hl			;470b
	ld d,(hl)			;470c
	inc hl			;470d
	push hl			;470e
	ex de,hl			;470f   ; el tiempo hasta que salen los perseguidores
	ld de,(0f2eeh)		;4710   ; menos lo que quita cada vuelta completa
	or a			;4714
	sbc hl,de		;4715
	ld (0f2ebh),hl		;4717   ; vueltas que faltan para los perseguidores
	pop hl			;471a
	ld e,(hl)			;471b
	inc hl			;471c
	ld d,(hl)			;471d
	inc hl			;471e
	push hl			;471f
	call carga_enemigos		;4720   ; los dibujos de sus enemigos
	call carga_thexder		;4723   ; los de Thexder
	pop hl			;4726   ; donde esta el plano
	ld e,(hl)			;4727
	inc hl			;4728
	ld d,(hl)			;4729
	inc hl			;472a
	ld (0f2e2h),de		;472b   ; donde estan las columnas del nivel
	ld e,(hl)			;472f   ; y la lista de enemigos
	inc hl			;4730
	ld d,(hl)			;4731
	inc hl			;4732
	ld (0f2e6h),de		;4733   ; donde esta la lista de enemigos
	ld e,(hl)			;4737   ; y los trozos de columna
	inc hl			;4738
	ld d,(hl)			;4739
	ld hl,0f2ach		;473a   ; que la interrupcion no toque la VRAM
	set 2,(hl)		;473d
	push hl			;473f
	call monta_plano		;4740   ; monta el plano
	pop hl			;4743
	res 2,(hl)		;4744
	call carga_avion_abajo		;4746   ; la figura del avion hacia abajo se habia perdido
	call para_fichas		;4749
	call borra_fichas		;474c
	ld hl,047a4h		;474f   ; que clase es cada ficha al empezar
	call estrena_fichas		;4752
	call haz_tablas_de_filas		;4755
	ld ix,0e320h		;4758   ; las fichas de enemigos se usan de paso
	ld iy,0ef70h		;475c   ; la lista de enemigos
marca_enemigos:		; Los enemigos que aun no se ven tambien ocupan sitio en el plano
	ld a,(iy+000h)		;4760   ; su fila y sus marcas en la lista
	inc a			;4763   ; FF: se acabo la lista
	ret z			;4764
	dec a			;4765
	and 03fh		;4766   ; su fila
	ld (ix+014h),a		;4768   ; su fila
	ld a,(iy+001h)		;476b   ; su columna
	ld (ix+012h),a		;476e   ; su columna
	ld a,(iy+002h)		;4771   ; su tipo en la lista
	and 001h		;4774   ; el bit 8 de la columna
	ld (ix+013h),a		;4776   ; su columna, el bit 8
	call pon_en_el_plano		;4779   ; al plano
	ld de,00004h		;477c   ; cuatro bytes por enemigo
	add iy,de		;477f
	jr marca_enemigos		;4781
estrena_fichas:
	ld b,02ah		;4783   ; 42 de enemigos
	ld ix,0e320h		;4785   ; la primera ficha de enemigo
	ld (ix-020h),001h		;4789   ; la clase 1, robot, para Thexder
	ld de,00020h		;478d
estrena_enemigo:
	ld (ix+000h),000h		;4790   ; su clase
	add ix,de		;4794
	djnz estrena_enemigo		;4796
	ld b,00eh		;4798   ; las 14 ultimas: explosiones y laser
estrena_resto:
	ld a,(hl)			;479a
	ld (ix+000h),a		;479b   ; su clase
	inc hl			;479e
	add ix,de		;479f
	djnz estrena_resto		;47a1
	ret			;47a3

; ----------------------------------------------------------------------
; DATOS clases_al_empezar: La clase de las 14 fichas que no son de enemigos:
;   cinco estallidos, el primer trozo del laser, otros siete y el final
;   0x47a4..0x47b2  (14 bytes)
DATA_clases_al_empezar:
	defb 008h,008h,008h,008h,008h,002h,003h,003h,003h,003h,003h,003h,003h,0ffh	; 47a4  ..............

; ----------------------------------------------------------------------
; DATOS enemigos_por_nivel: Que tipos de enemigo carga cada nivel, acabados en
;   FF. Ocho listas: el 3 y el 4 comparten la suya, y el 5 y el 6 tambien
;   0x47b2..0x4825  (115 bytes)
DATA_enemigos_por_nivel:
	defb 003h,020h,016h,022h,014h,01eh,013h,017h,02ah,000h,0ffh,002h,008h,013h,014h,01eh	; 47b2  . ."....*.......
	defb 01ch,022h,023h,02ah,000h,0ffh,004h,002h,008h,023h,01ah,014h,01fh,01eh,013h,02ah	; 47c2  ."#*.....#.....*
	defb 027h,028h,024h,026h,02bh,02dh,000h,0ffh,004h,00fh,00bh,00ah,010h,01bh,014h,01eh	; 47d2  '($&+-..........
	defb 013h,02ah,005h,001h,000h,0ffh,005h,001h,026h,024h,027h,02bh,02ch,01bh,014h,01fh	; 47e2  .*......&$'+,...
	defb 01fh,013h,02dh,02ah,028h,029h,000h,0ffh,005h,001h,027h,028h,029h,012h,007h,011h	; 47f2  ..-*()....'()...
	defb 019h,021h,01fh,01dh,01eh,02ah,000h,0ffh,006h,024h,00eh,00dh,015h,012h,021h,027h	; 4802  .!...*...$....!'
	defb 028h,029h,026h,02ah,02bh,000h,0ffh,009h,025h,024h,026h,029h,02ch,02dh,028h,01dh	; 4812  ()&*+...%$&),-(.
	defb 02ah,000h,0ffh	; 4822

; ----------------------------------------------------------------------
; DATOS niveles: Diez niveles de cinco direcciones: vueltas que faltan para
;   los perseguidores (FFFF: 73 minutos), tipos, columnas, lista de enemigos y
;   trozos
;   0x4825..0x4889  (100 bytes)
DATA_niveles:
	defw 0ffffh,047b2h,08e1fh,09097h,08eb3h	; 4825
	defw 00c00h,047bdh,091fch,09421h,0929dh	; 482f
	defw 00c00h,047c8h,0952bh,097edh,095fah	; 4839
	defw 00c00h,047c8h,09951h,09c27h,099ebh	; 4843
	defw 00c00h,047dah,09dcch,0a34fh,09ef5h	; 484d
	defw 00c00h,047dah,0a404h,0a80eh,0a4ech	; 4857
	defw 00c00h,047e8h,0a905h,0ace0h,0a9f0h	; 4861
	defw 00c00h,047fah,0ae9ch,0b20ah,0af84h	; 486b
	defw 00900h,0480ah,0b328h,0b8f6h,0b45ch	; 4875
	defw 0ffffh,04819h,0b9cdh,0ba17h,0b9f2h	; 487f

; ======================================================================
; CODIGO 0x4889..0x4971  (232 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== MUEVE TODAS LAS FICHAS =====
; ----------------------------------------------------------------------
mueve_fichas:		; Cada ficha, a la rutina de su clase
	ld b,038h		;4889   ; 56 fichas de 32 bytes
	ld ix,0e300h		;488b   ; la ficha de Thexder: su clase
mueve_ficha:
	push bc			;488f
	push ix		;4890
	ld a,(ix+000h)		;4892   ; la clase
	or a			;4895
	jp z,mueve_ficha_acaba		;4896   ; libre
	ld l,a			;4899
	ld h,000h		;489a
	add hl,hl			;489c
	ld de,04971h		;489d   ; dos bytes por clase
	add hl,de			;48a0
	ld a,(hl)			;48a1
	inc hl			;48a2
	ld h,(hl)			;48a3
	ld l,a			;48a4
	ld a,h			;48a5
	cp 0e4h		;48a6   ; una rutina por encima de E400 no puede ser del cartucho
	jp nc,mueve_ficha_acaba		;48a8
	ld de,mueve_ficha_despues		;48ab   ; donde se vuelve
	push de			;48ae
	ld (hl),000h		;48af   ; escribe un cero en la rutina a la que va a saltar. En un cartucho no pasa nada; en una copia cargada en RAM, la estropea
	jp (hl)			;48b1   ; a la rutina de la clase
mueve_ficha_despues:
	call siguiente_dibujo		;48b2   ; siguiente dibujo
	ld hl,(0f2cdh)		;48b5   ; donde cae en la zona de juego
	ld (ix+017h),l		;48b8
	ld (ix+018h),h		;48bb   ; donde cae, la parte alta
	ld a,(ix+001h)		;48be   ; sus marcas
	and 0c1h		;48c1   ; un enemigo de letras en marcha?
	cp 0c0h		;48c3
	jr nz,mira_la_siguiente		;48c5
	ld a,(0f2ddh)		;48c7   ; con el escudo, tocarlo lo destruye
	or a			;48ca
	jr z,vuelve_a_marcar		;48cb
	bit 5,(ix+001h)		;48cd   ; dentro de la pantalla
	jr z,vuelve_a_marcar		;48d1
	ld a,(0e314h)		;48d3   ; la fila de Thexder
	ld b,a			;48d6
	ld a,(ix+014h)		;48d7   ; su fila
	inc a			;48da   ; una de margen
	sub b			;48db
	jr c,vuelve_a_marcar		;48dc   ; queda por encima
	ex af,af'			;48de
	ld a,(0e316h)		;48df   ; su tamano
	cp 043h		;48e2   ; en forma de robot es mas alto
	jr nz,toca_avion		;48e4
	ex af,af'			;48e6
	cp 005h		;48e7   ; el robot, cinco filas
	jr toca_filas		;48e9
toca_avion:
	ex af,af'			;48eb
	cp 004h		;48ec   ; el avion, cuatro
toca_filas:
	jr nc,vuelve_a_marcar		;48ee   ; queda por debajo
	ld de,(0e312h)		;48f0   ; la columna de Thexder
	ld l,(ix+012h)		;48f4   ; su columna
	ld h,(ix+013h)		;48f7   ; su columna, el bit 8
	inc hl			;48fa
	or a			;48fb
	sbc hl,de		;48fc   ; a la derecha de Thexder?
	jr c,vuelve_a_marcar		;48fe
	ld a,h			;4900   ; demasiado lejos
	or a			;4901
	jr nz,vuelve_a_marcar		;4902
	ld a,l			;4904
	cp 004h		;4905   ; cuatro columnas
	jr nc,vuelve_a_marcar		;4907
	push ix		;4909
	ld a,004h		;490b   ; sonido 4: estallido
	call suena_y_escudo		;490d
	pop ix		;4910
	ld a,(ix+019h)		;4912   ; los golpes que aguanta
	or a			;4915   ; aguanta mas golpes?
	jr z,mata_con_escudo		;4916
	dec (ix+019h)		;4918   ; uno menos
	jr vuelve_a_marcar		;491b
mata_con_escudo:
	xor a			;491d   ; libre
	ld (ix+000h),a		;491e   ; su clase
	ld (ix+001h),a		;4921   ; sus marcas
	ld a,(ix+01fh)		;4924   ; sus puntos. La energia y el tope que daria con el laser, no
	and 00fh		;4927
	call suma_puntos		;4929   ; al marcador
	jr mira_la_siguiente		;492c
vuelve_a_marcar:
	bit 4,(ix+001h)		;492e   ; se ha movido?
	call nz,pon_en_el_plano		;4932   ; su sitio nuevo, en el plano
mira_la_siguiente:
	ld a,(ix+020h)		;4935   ; la ficha que sigue es la primera explosion: se acabaron las de letras
	cp 008h		;4938
	jr nz,mueve_ficha_acaba		;493a
	ld hl,0f299h		;493c   ; si esta vuelta ya se han pintado los enemigos
	bit 0,(hl)		;493f   ; esta vuelta ya se han pintado
	jr nz,mueve_ficha_acaba		;4941
	set 0,(hl)		;4943
	call despliega		;4945   ; la zona de juego, limpia
	call pinta_objetos		;4948   ; y todos encima
mueve_ficha_acaba:
	pop ix		;494b
	ld a,(ix+006h)		;494d   ; si hay que cambiar de dibujo
	and 020h		;4950   ; deja solo la marca de parada
	ld (ix+006h),a		;4952   ; si hay que cambiar de dibujo
	bit 0,(ix+001h)		;4955   ; es Thexder?
	jr z,mueve_ficha_otra		;4959
	ld a,(ix+015h)		;495b   ; lo que ha hecho en esta vuelta
	ld (0f2a4h),a		;495e   ; lo que ha hecho en esta vuelta, para la siguiente
	and 0c3h		;4961   ; fuera subir, bajar, izquierda y derecha
	ld (ix+015h),a		;4963   ; lo que ha hecho en esta vuelta
mueve_ficha_otra:
	ld bc,00020h		;4966
	add ix,bc		;4969
	pop bc			;496b
	dec b			;496c
	jp nz,mueve_ficha		;496d
clase_libre:
	ret			;4970

; ----------------------------------------------------------------------
; DATOS rutina_por_clase: 0 libre, 1 robot, 2 laser, 3 laser que sigue, 4
;   laser del centro, 5 enemigo, 6 transformandose, 7 avion, 8 estallido, 9
;   perseguidor
;   0x4971..0x4985  (20 bytes)
DATA_rutina_por_clase:
	defw 04970h,04b04h,06309h,063a4h,0658eh	; 4971
	defw 059c1h,054d4h,04b04h,05d95h,059c1h	; 497b

; ======================================================================
; CODIGO 0x4985..0x4a72  (237 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA LISTA DE ENEMIGOS =====
; ----------------------------------------------------------------------
despierta_enemigos:		; Los de la lista que entran en las 32 columnas de la pantalla pasan a una ficha
	ld ix,0ef70h		;4985   ; la lista del nivel
despierta_uno:
	ld a,(ix+000h)		;4989   ; su fila y sus marcas en la lista
	inc a			;498c
	ret z			;498d   ; FF: el final
	inc a			;498e
	jp z,despierta_otro		;498f   ; FE: ya tiene ficha
	inc a			;4992
	jp z,despierta_otro		;4993   ; FD: destruido
	ld de,(0f2b1h)		;4996   ; la izquierda de la pantalla
	ld l,(ix+001h)		;499a   ; su columna en la lista
	ld a,(ix+002h)		;499d   ; su tipo en la lista
	and 001h		;49a0
	ld h,a			;49a2
	sbc hl,de		;49a3
	jp c,despierta_otro		;49a5   ; aun mas a la izquierda
	ld a,01fh		;49a8   ; 31 columnas
	cp l			;49aa
	jp c,despierta_otro		;49ab   ; mas a la derecha
	xor a			;49ae
	or h			;49af
	jp nz,despierta_otro		;49b0
	ex de,hl			;49b3
	ld hl,0e300h		;49b4   ; busca una ficha libre
	ld bc,00020h		;49b7
busca_ficha:
	ld a,(hl)			;49ba
	inc a			;49bb
	ret z			;49bc   ; no queda ninguna
	dec a			;49bd
	or a			;49be
	jr z,estrena_ficha		;49bf
	cp 009h		;49c1   ; o la de un perseguidor, que pierde el sitio
	jr z,estrena_ficha		;49c3
	add hl,bc			;49c5
	jr busca_ficha		;49c6
estrena_ficha:
	push hl			;49c8   ; IY, la ficha; HL, su linea en la lista
	pop iy		;49c9
	push ix		;49cb
	pop hl			;49cd
	ld (iy+001h),000h		;49ce   ; sin marcas
	ld a,(ix+000h)		;49d2   ; su fila y sus marcas en la lista
	ld c,a			;49d5
	and 03fh		;49d6   ; los seis bits bajos: la fila
	ld (iy+014h),a		;49d8   ; su fila
	bit 7,c		;49db   ; bit 7: ya no va disfrazado
	jr z,ficha_disfrazada		;49dd
	ld (iy+01fh),0efh		;49df   ; la mascara que quita el disfraz
	jr ficha_datos		;49e3
ficha_disfrazada:
	ld (iy+01fh),0ffh		;49e5   ; la que lo deja
ficha_datos:
	ld a,(ix+001h)		;49e9   ; columna
	ld (iy+012h),a		;49ec   ; su columna
	ld a,(ix+002h)		;49ef   ; su tipo en la lista
	ld b,a			;49f2
	and 001h		;49f3
	ld (iy+013h),a		;49f5   ; su columna, el bit 8
	ld a,(ix+003h)		;49f8   ; sus golpes en la lista
	ld d,a			;49fb
	and 00fh		;49fc   ; la mitad baja: los golpes que aguanta
	ld (iy+019h),a		;49fe   ; los golpes que aguanta
	srl d		;4a01   ; la alta: como se mueve
	srl d		;4a03
	srl d		;4a05
	srl d		;4a07
	ld (iy+011h),d		;4a09   ; como se mueve
	ld (iy+01bh),l		;4a0c   ; para devolverla a la lista
	ld (iy+01ch),h		;4a0f   ; su linea en la lista, la parte alta
	srl b		;4a12   ; el tipo
	ld (iy+01dh),b		;4a14   ; su tipo
	ld (ix+000h),0feh		;4a17   ; FE: en marcha
	set 5,(iy+001h)		;4a1b   ; dentro de la pantalla
	ld (iy+004h),000h		;4a1f   ; su dibujo
	ld (iy+000h),005h		;4a23   ; clase 5: enemigo
	ld a,b			;4a27
	add a,a			;4a28
	ld e,a			;4a29   ; dos bytes por tipo
	ld d,000h		;4a2a
	ld hl,05a72h		;4a2c   ; lo que da cada tipo al destruirlo
	add hl,de			;4a2f
	ld b,(hl)			;4a30
	ld (iy+01eh),b		;4a31   ; energia y tope
	inc hl			;4a34
	ld a,(hl)			;4a35   ; puntos, y disfraz en el bit 4
	and (iy+01fh)		;4a36   ; sus puntos, y si va disfrazado
	ld (iy+01fh),a		;4a39
	bit 6,c		;4a3c   ; bit 6: de los de 99 golpes
	jr z,ficha_pared		;4a3e
	set 5,(iy+01fh)		;4a40   ; que se recuerde al devolverlo
	ld a,(iy+01dh)		;4a44   ; su tipo
	ld hl,04a72h		;4a47   ; estos cuatro tipos tienen su manera de moverse
	ld bc,00004h		;4a4a
	cpir		;4a4d
	ld hl,04a76h		;4a4f   ; lo que le queda por mirar a CPIR elige la entrada
	add hl,bc			;4a52
	ld a,(hl)			;4a53
	ld (iy+011h),a		;4a54   ; como se mueve
	ld a,(ix+003h)		;4a57   ; aqui el byte entero son los golpes: 99
	ld (iy+019h),a		;4a5a   ; los golpes que aguanta
	jr despierta_otro		;4a5d
ficha_pared:
	ld a,(iy+01dh)		;4a5f   ; su tipo
	cp 02ah		;4a62   ; el trozo de pared se rompe al primer golpe
	jr nz,despierta_otro		;4a64
	ld (iy+019h),000h		;4a66   ; los golpes que aguanta
despierta_otro:
	ld de,00004h		;4a6a
	add ix,de		;4a6d
	jp despierta_uno		;4a6f

; ----------------------------------------------------------------------
; DATOS tipos_fuertes: 25, 26, 17 y 1F, los que se mueven a su manera cuando
;   aguantan 99 golpes; y como, contado desde el final: 3 para cualquier otro
;   y para el 1F, 3, 1 y 2
;   0x4a72..0x4a7a  (8 bytes)
DATA_tipos_fuertes:
	defb 025h,026h,017h,01fh,003h,003h,001h,002h	; 4a72  %&......

; ======================================================================
; CODIGO 0x4a7a..0x4b40  (198 bytes)
; ======================================================================


perseguidores:		; Si se tarda demasiado, salen de los lados de Thexder y no se acaban
	ld hl,(0f2ebh)		;4a7a   ; el tiempo que queda
	ld a,l			;4a7d
	or h			;4a7e
	jr z,perseguidores_salen		;4a7f   ; se acabo
	dec hl			;4a81   ; una vuelta menos
	ld (0f2ebh),hl		;4a82   ; vueltas que faltan para los perseguidores
	ret			;4a85
perseguidores_salen:
	ld a,(0f2cah)		;4a86   ; la cuenta de vueltas del juego
	and 00fh		;4a89   ; uno cada 16 vueltas
	ret nz			;4a8b
	ld a,(0e314h)		;4a8c   ; la fila de Thexder
	cp 00eh		;4a8f   ; en las filas de abajo...
	jr c,perseguidor_ficha		;4a91
	ld hl,(0e312h)		;4a93   ; la columna de Thexder
	ld de,00170h		;4a96   ; ...a partir de la columna 368 ya no salen: es el final del nivel
	or a			;4a99
	sbc hl,de		;4a9a
	ret nc			;4a9c
perseguidor_ficha:
	ld hl,0e840h		;4a9d   ; de la ultima ficha hacia atras
perseguidor_busca:
	ld a,(hl)			;4aa0
	or a			;4aa1
	jr z,perseguidor_lado		;4aa2
	cp 001h		;4aa4   ; ha llegado a Thexder: no hay sitio
	ret z			;4aa6
	cp 007h		;4aa7
	ret z			;4aa9
	cp 005h		;4aaa   ; un enemigo corriente: tampoco
	ret z			;4aac
	ld de,0ffe0h		;4aad   ; otro perseguidor: mira la de antes
	add hl,de			;4ab0
	jr perseguidor_busca		;4ab1
perseguidor_lado:
	ld a,r		;4ab3   ; al azar: izquierda o derecha
	bit 0,a		;4ab5
	jr z,perseguidor_derecha		;4ab7
	ld de,0fff2h		;4ab9   ; 14 columnas a la izquierda
	xor a			;4abc   ; y va a la derecha
	ex af,af'			;4abd
	jr perseguidor_nace		;4abe
perseguidor_derecha:
	ld de,0000fh		;4ac0   ; 15 a la derecha
	ld a,004h		;4ac3   ; y va a la izquierda
	ex af,af'			;4ac5
perseguidor_nace:
	push hl			;4ac6
	pop ix		;4ac7
	ld a,(0e314h)		;4ac9   ; a la altura de Thexder
	ld (ix+014h),a		;4acc   ; su fila
	ld hl,(0e312h)		;4acf   ; la columna de Thexder
	add hl,de			;4ad2
	call pon_columna		;4ad3   ; y se apunta
	call busca_en_el_plano		;4ad6   ; hay sitio en el plano?
	call cuatro_letras		;4ad9   ; una fila del plano
	ld c,d			;4adc
	call cuatro_letras		;4add   ; una fila del plano
	ld a,d			;4ae0
	or c			;4ae1
	and 03ch		;4ae2
	ret nz			;4ae4   ; no: sera otra vez
	ld (ix+011h),004h		;4ae5   ; vuela en ocho direcciones
	ld (ix+000h),009h		;4ae9   ; clase 9
	xor a			;4aed   ; tipo 0, y no sale de ninguna lista
	ld (ix+01dh),a		;4aee   ; su tipo
	ld (ix+01ch),a		;4af1   ; su linea en la lista, la parte alta
	ld (ix+01eh),a		;4af4   ; la energia y el tope que da
	ld (ix+019h),00dh		;4af7   ; 13 golpes
	ld (ix+01fh),007h		;4afb   ; 700 puntos
	ex af,af'			;4aff
	ld (ix+008h),a		;4b00   ; su rumbo
	ret			;4b03

; ----------------------------------------------------------------------
; ===== THEXDER =====
; ----------------------------------------------------------------------
thexder:		; Clases 1 (robot) y 7 (avion)
	bit 7,(ix+001h)		;4b04   ; en marcha?
	jr nz,$+63		;4b08   ; si
	ld hl,04b40h		;4b0a   ; no: su ficha por primera vez
	ld de,08080h		;4b0d   ; X e Y de sprite, que aqui no se usan
	call prepara_ficha		;4b10   ; seis pasos, un dibujo por vuelta, 3 letras de ancho y 4 de alto
	ld a,001h		;4b13   ; volvera a ser robot, y es tambien el numero de la musica
	ld (ix+00dh),a		;4b15   ; la clase que tendra despues
	call suena		;4b18   ; que suene
	ld a,0c1h		;4b1b   ; en marcha, de letras y es Thexder
	ld (ix+001h),a		;4b1d   ; sus marcas
	ld hl,00013h		;4b20   ; columna 19
	ld (0e312h),hl		;4b23   ; la columna de Thexder
	ld (ix+014h),00bh		;4b26   ; fila 11
	ld a,060h		;4b2a   ; 96 bytes de dibujo
	ld (0f2c6h),a		;4b2c   ; bytes de la figura: 72 o 96
	ld a,004h		;4b2f
	ld (0f2c8h),a		;4b31   ; por donde iba el giro
	ld a,007h		;4b34   ; en los tres tercios
	ld (0f2d0h),a		;4b36   ; que tercios hay que refrescar; bit 7, esta explotando
	inc a			;4b39
	ld (0f2b4h),a		;4b3a   ; figura 8: robot mirando a la derecha
	jp situa		;4b3d   ; donde cae en la pantalla

; ----------------------------------------------------------------------
; DATOS ficha_de_thexder: Dibujo 4, color 0, seis pasos, una vuelta por paso,
;   tamano 4 x 3 y figuras en 0x5474
;   0x4b40..0x4b47  (7 bytes)
DATA_ficha_de_thexder:
	defb 004h,000h,006h,001h,043h,074h,054h	; 4b40

; ======================================================================
; CODIGO 0x4b47..0x4bda  (147 bytes)
; ======================================================================


thexder_manda:
	bit 1,(ix+015h)		;4b47   ; viene de girar sin sitio?
	jr z,thexder_lee_mando		;4b4b
	call lee_mando		;4b4d   ; se lee, pero no se le hace caso
	ld a,004h		;4b50   ; 4: ninguna direccion
	ld (0f297h),a		;4b52   ; la direccion del mando, de 0 a 8
	jr thexder_gira		;4b55
thexder_lee_mando:
	call lee_mando		;4b57   ; el mando y las teclas
	ld a,(0f297h)		;4b5a   ; la direccion del mando, de 0 a 8
thexder_gira:
	ld hl,0e315h		;4b5d   ; lo que ha hecho Thexder en esta vuelta
	bit 6,(hl)		;4b60   ; esta dandose la vuelta?
	push hl			;4b62
	call nz,date_la_vuelta		;4b63   ; siguiente figura del giro
	pop hl			;4b66
	bit 7,(hl)		;4b67   ; el avion quiere ir casi al reves?
	jr z,thexder_se_mueve		;4b69
	res 7,(hl)		;4b6b
	ld a,(0e301h)		;4b6d   ; mira al otro lado...
	xor 002h		;4b70
	ld (0e301h),a		;4b72   ; las marcas de Thexder
	call alrededor		;4b75   ; que tiene alrededor
	call transforma		;4b78   ; ...y se vuelve robot
	jr thexder_manda		;4b7b
thexder_se_mueve:
	call manda		;4b7d   ; lo que toque segun la direccion
	ld a,(0e301h)		;4b80   ; las marcas de Thexder
	bit 4,a		;4b83   ; se ha movido?
	jr nz,thexder_dispara		;4b85
	ld a,(0f297h)		;4b87   ; 9: ni recto ni de lado
	cp 009h		;4b8a
	jr nz,thexder_dispara		;4b8c
	ld a,004h		;4b8e   ; como si no se pulsara nada
	ld (0f297h),a		;4b90   ; la direccion del mando, de 0 a 8
	call manda		;4b93
thexder_dispara:
	call anima_y_dispara		;4b96   ; figura, laser y escudo
	ld a,(0e300h)		;4b99   ; robot?
	dec a			;4b9c
	jr z,thexder_a_la_pantalla		;4b9d
	ld a,(0e301h)		;4b9f   ; el avion que no ha podido moverse
	bit 4,a		;4ba2
	call z,transforma		;4ba4   ; se vuelve robot o da media vuelta
thexder_a_la_pantalla:
	set 6,(ix+006h)		;4ba7   ; que cambie de dibujo en cada vuelta
	call marca_tercios		;4bab   ; los tercios que pisa
	call situa		;4bae   ; su sitio en la pantalla
	push ix		;4bb1
	call despierta_enemigos		;4bb3   ; los enemigos que asoman
	call perseguidores		;4bb6   ; y los que persiguen
	pop ix		;4bb9
	ret			;4bbb
manda_otra_cosa:		; Nadie llega aqui: falta quien cargue A
	ld (0f297h),a		;4bbc   ; la direccion del mando, de 0 a 8
manda:
	res 4,(ix+001h)		;4bbf   ; aun no se ha movido
	call alrededor		;4bc3   ; que hay alrededor
	ret c			;4bc6   ; fuera de la pantalla
	ld a,(0f297h)		;4bc7   ; de 0 a 8
manda_2:
	ld hl,04bdah		;4bca
salta_por_tabla:		; Salta a la entrada A de la tabla HL. La usan Thexder y los enemigos
	cp 009h		;4bcd   ; mas de 8: no hay movimiento
	ret nc			;4bcf
	add a,a			;4bd0
	ld e,a			;4bd1
	ld d,000h		;4bd2
	add hl,de			;4bd4
	ld a,(hl)			;4bd5
	inc hl			;4bd6
	ld h,(hl)			;4bd7
	ld l,a			;4bd8
	jp (hl)			;4bd9   ; a la rutina de esa direccion

; ----------------------------------------------------------------------
; DATOS tabla_de_direcciones: Del 0, abajo a la izquierda, al 8, arriba a la
;   derecha
;   0x4bda..0x4bec  (18 bytes)
DATA_tabla_de_direcciones:
	defw 04bech,04c58h,04cddh,04d4ah,04db0h,04de3h,04e4ch,04eb6h,04f3ah	; 4bda

; ======================================================================
; CODIGO 0x4bec..0x546e  (2178 bytes)
; ======================================================================


abajo_izquierda:
	ld a,(ix+000h)		;4bec   ; su clase
	dec a			;4bef
	jp z,transforma		;4bf0   ; el robot se transforma en avion
	ld a,(0f2c5h)		;4bf3   ; lo que tiene libre
	ld c,a			;4bf6
	and 029h		;4bf7   ; izquierda, abajo y la esquina
	cp 029h		;4bf9
	jr nz,abajo_izquierda_roza		;4bfb
	call ve_a_la_izquierda		;4bfd   ; si las tres lo estan, en diagonal
	call baja		;4c00   ; una fila abajo
	jr corrige_izquierda		;4c03
abajo_izquierda_roza:
	xor a			;4c05   ; si no, uno de los dos: el que no tocara la vez anterior
	ld hl,0f2a4h		;4c06   ; lo que hizo en la vuelta anterior
	bit 3,(hl)		;4c09   ; bajo?
	jr z,abajo_izquierda_baja		;4c0b
abajo_izquierda_lado:
	bit 0,c		;4c0d   ; libre a la izquierda?
	jr z,abajo_izquierda_nada		;4c0f
	call ve_a_la_izquierda		;4c11   ; a la izquierda
	jr corrige_izquierda		;4c14
abajo_izquierda_nada:
	or a			;4c16
	ret nz			;4c17   ; ya se han probado los dos
	inc a			;4c18
abajo_izquierda_baja:
	bit 3,c		;4c19   ; libre por debajo?
	jr z,abajo_izquierda_otra		;4c1b
	call baja		;4c1d   ; una fila abajo
	jr corrige_izquierda		;4c20
abajo_izquierda_otra:
	or a			;4c22
	ret nz			;4c23
	inc a			;4c24
	jr abajo_izquierda_lado		;4c25
pisa_izquierda:		; El robot que anda a la izquierda: cae si no hay suelo
	ld a,(0f2c5h)		;4c27   ; que lados hay libres
	bit 0,a		;4c2a   ; pared a la izquierda
	jr z,pisa_izquierda_cae		;4c2c
	bit 5,a		;4c2e   ; la esquina de abajo, libre
	jr nz,pisa_izquierda_cae		;4c30
	bit 3,a		;4c32   ; un pie en el suelo y otro no: aguanta
	ret nz			;4c34
	jr nz,corrige_izquierda		;4c35   ; no salta nunca: el RET NZ de antes ya se ha ido
pisa_izquierda_cae:
	call baja		;4c37   ; una fila abajo
corrige_izquierda:		; El avion que ha rozado una pared sigue solo por donde ha podido
	ld a,(ix+000h)		;4c3a   ; su clase
	cp 007h		;4c3d   ; solo el avion
	ret nz			;4c3f
	ld a,(0e315h)		;4c40   ; lo que ha hecho
	bit 4,a		;4c43   ; fue a la izquierda?
	jr z,corrige_a_abajo		;4c45
	bit 3,a		;4c47
	ret nz			;4c49   ; y abajo: en diagonal, como se pidio
corrige_a_izquierda:
	ld a,001h		;4c4a   ; 1: izquierda
corrige_ya:
	ld (0f297h),a		;4c4c   ; la direccion del mando, de 0 a 8
	ret			;4c4f
corrige_a_abajo:
	bit 3,a		;4c50
	jr z,corrige_a_izquierda		;4c52
	ld a,003h		;4c54   ; 3: abajo
	jr corrige_ya		;4c56
izquierda:
	ld a,(0e300h)		;4c58   ; la ficha de Thexder: su clase
	dec a			;4c5b
	jr nz,izquierda_ya		;4c5c   ; el avion
	ld a,(0f2c5h)		;4c5e   ; el robot, si no hay suelo...
	bit 3,a		;4c61
	call nz,baja		;4c63   ; ...cae
	bit 4,(ix+001h)		;4c66   ; sus marcas
	jr z,izquierda_ya		;4c6a
	call alrededor_abajo		;4c6c   ; lo que tiene alrededor una fila mas abajo
izquierda_ya:
	call ve_a_la_izquierda		;4c6f   ; una columna
	bit 4,(ix+001h)		;4c72   ; ha podido?
	jr nz,izquierda_fin		;4c76
	ld a,(0f2c5h)		;4c78   ; hay un escalon: por arriba?
	bit 2,a		;4c7b
	jr z,izquierda_fin		;4c7d
	ex af,af'			;4c7f
	call alrededor_arriba		;4c80   ; lo que habria alrededor una fila mas arriba
	ld a,(0f2c5h)		;4c83   ; que lados hay libres
	bit 0,a		;4c86   ; libre a la izquierda?
	jr z,izquierda_no_sube		;4c88
	call ve_a_la_izquierda		;4c8a   ; a la izquierda
	call sube_ya		;4c8d   ; y arriba
	ld a,(ix+000h)		;4c90   ; su clase
	cp 007h		;4c93   ; el avion sube en diagonal
	ret nz			;4c95
	ld a,002h		;4c96   ; 2: arriba a la izquierda
	ld (0f297h),a		;4c98   ; la direccion del mando, de 0 a 8
	ret			;4c9b
izquierda_no_sube:
	ex af,af'			;4c9c
	ld (0f2c5h),a		;4c9d   ; lo de antes
izquierda_fin:
	ex af,af'			;4ca0
	ld a,(ix+000h)		;4ca1   ; su clase
	dec a			;4ca4
	jr nz,izquierda_avion		;4ca5
	ld (0f2c7h),a		;4ca7   ; no esta saltando
	jp pisa_izquierda		;4caa   ; cae si no pisa
izquierda_avion:
	bit 4,(ix+001h)		;4cad   ; sus marcas
	ret nz			;4cb1   ; ya se ha movido
	ex af,af'			;4cb2
	bit 3,a		;4cb3   ; hay sitio debajo?
	ret z			;4cb5
	ex af,af'			;4cb6
	call alrededor_abajo		;4cb7   ; lo que habria una fila mas abajo
	ld a,(0f2c5h)		;4cba   ; que lados hay libres
	bit 0,a		;4cbd   ; libre a la izquierda?
	jp z,izquierda_atascado		;4cbf
	call ve_a_la_izquierda		;4cc2   ; a la izquierda
	ex af,af'			;4cc5
	ld (0f2c5h),a		;4cc6   ; que lados hay libres
	call baja_ya		;4cc9   ; y abajo
	ld a,(ix+000h)		;4ccc   ; su clase
	cp 007h		;4ccf
	ret nz			;4cd1
	ld a,000h		;4cd2   ; 0: abajo a la izquierda
	ld (0f297h),a		;4cd4   ; la direccion del mando, de 0 a 8
	ret			;4cd7
izquierda_atascado:
	ex af,af'			;4cd8
	ld (0f2c5h),a		;4cd9   ; que lados hay libres
	ret			;4cdc
arriba_izquierda:
	ld a,(0f2c5h)		;4cdd   ; que lados hay libres
	ld c,a			;4ce0
	and 015h		;4ce1   ; izquierda, arriba y la esquina
	cp 015h		;4ce3
	jr nz,arriba_izquierda_roza		;4ce5
	call ve_a_la_izquierda		;4ce7   ; las tres libres: en diagonal
	call sube		;4cea   ; una fila arriba
	jr arriba_izquierda_fin		;4ced
arriba_izquierda_roza:
	xor a			;4cef
	ld hl,0f2a4h		;4cf0   ; lo que hizo Thexder en la vuelta anterior
	bit 2,(hl)		;4cf3   ; subio la vez anterior?
	jr z,arriba_izquierda_sube		;4cf5
arriba_izquierda_lado:
	bit 0,c		;4cf7   ; libre a la izquierda?
	jr z,arriba_izquierda_nada		;4cf9
	call ve_a_la_izquierda		;4cfb   ; a la izquierda
	ld a,(0e300h)		;4cfe   ; la ficha de Thexder: su clase
	dec a			;4d01
	jr nz,arriba_izquierda_fin		;4d02   ; el avion
	bit 4,(ix+001h)		;4d04   ; sus marcas
	jr z,sigue_a_izquierda		;4d08
	ld de,0ffffh		;4d0a   ; el robot: desde una columna mas alla
	call alrededor_a		;4d0d
	call sube		;4d10   ; sigue el salto
	jr arriba_izquierda_fin		;4d13
arriba_izquierda_nada:
	or a			;4d15
	jr nz,arriba_izquierda_fin		;4d16   ; ya se han probado los dos
	inc a			;4d18
arriba_izquierda_sube:
	push af			;4d19
	call sube		;4d1a   ; el robot salta y el avion sube
	pop af			;4d1d
	bit 4,(ix+001h)		;4d1e   ; ha podido?
	jr z,arriba_izquierda_otra		;4d22
	jr arriba_izquierda_fin		;4d24
arriba_izquierda_otra:
	or a			;4d26
	jr nz,arriba_izquierda_fin		;4d27
	inc a			;4d29
	jr arriba_izquierda_lado		;4d2a
arriba_izquierda_fin:
	ld a,(0e300h)		;4d2c   ; la ficha de Thexder: su clase
	cp 007h		;4d2f
	ret nz			;4d31   ; solo el avion
	ld a,(0e315h)		;4d32   ; lo que ha hecho Thexder en esta vuelta
	bit 4,a		;4d35   ; fue a la izquierda?
	jr z,sigue_a_arriba		;4d37
	bit 2,a		;4d39   ; y arriba
	ret nz			;4d3b
sigue_a_izquierda:
	ld a,001h		;4d3c   ; 1: izquierda
sigue_ya:
	ld (0f297h),a		;4d3e   ; la direccion del mando, de 0 a 8
	ret			;4d41
sigue_a_arriba:
	bit 2,a		;4d42
	jr z,sigue_a_izquierda		;4d44
	ld a,005h		;4d46   ; 5: arriba
	jr sigue_ya		;4d48
abajo:
	ld a,(ix+000h)		;4d4a   ; su clase
	dec a			;4d4d
	jp z,transforma		;4d4e   ; el robot se transforma en avion
	call baja		;4d51   ; el avion baja
	bit 4,(ix+001h)		;4d54   ; ha podido
	ret nz			;4d58
	ld l,(ix+017h)		;4d59   ; donde cae en la zona de juego
	ld h,(ix+018h)		;4d5c   ; donde cae, la parte alta
	ld a,(0f2c5h)		;4d5f   ; que lados hay libres
	bit 0,a		;4d62   ; no: un hueco a la izquierda?
	jr z,abajo_mira_derecha		;4d64
	ex af,af'			;4d66
	push hl			;4d67
	dec hl			;4d68   ; lo que habria una columna a la izquierda
	call alrededor_de		;4d69   ; que hay alrededor
	call baja		;4d6c   ; cabe por ahi?
	pop hl			;4d6f
	bit 4,(ix+001h)		;4d70   ; sus marcas
	jr z,abajo_por_la_derecha		;4d74
	ex af,af'			;4d76
	ld (0f2c5h),a		;4d77   ; que lados hay libres
	call mueve_izquierda		;4d7a   ; a la izquierda
	ld a,000h		;4d7d   ; 0: abajo a la izquierda
	ld (0f297h),a		;4d7f   ; la direccion del mando, de 0 a 8
	ret			;4d82
abajo_por_la_derecha:
	ex af,af'			;4d83
	ld (0f2c5h),a		;4d84   ; que lados hay libres
abajo_mira_derecha:
	bit 1,a		;4d87   ; un hueco a la derecha?
	jr z,abajo_topa		;4d89
	ex af,af'			;4d8b
	inc hl			;4d8c   ; lo que habria una columna a la derecha
	call alrededor_de		;4d8d   ; que hay alrededor
	call baja		;4d90   ; una fila abajo
	bit 4,(ix+001h)		;4d93   ; sus marcas
	jr z,abajo_no_cabe		;4d97
	ex af,af'			;4d99
	ld (0f2c5h),a		;4d9a   ; que lados hay libres
	call mueve_derecha		;4d9d   ; a la derecha
	ld a,006h		;4da0   ; 6: abajo a la derecha
	ld (0f297h),a		;4da2   ; la direccion del mando, de 0 a 8
	ret			;4da5
abajo_no_cabe:
	ex af,af'			;4da6
	ld (0f2c5h),a		;4da7   ; que lados hay libres
abajo_topa:
	ld a,009h		;4daa   ; 9: ha topado
	ld (0f297h),a		;4dac   ; la direccion del mando, de 0 a 8
	ret			;4daf
sin_direccion:
	ld a,(ix+000h)		;4db0   ; su clase
	dec a			;4db3
	jr z,robot_quieto		;4db4   ; el robot
	cp 006h		;4db6
	ret nz			;4db8   ; ni robot ni avion
	ld a,(0f2b5h)		;4db9   ; el avion no se para nunca: sigue hacia donde iba
	ld hl,0548ah		;4dbc   ; la tabla de rumbos, desde el final
	ld bc,00009h		;4dbf
	cpdr		;4dc2   ; de rumbo a direccion del mando
	ld a,c			;4dc4
	jp manda_2		;4dc5   ; como si se pulsara
robot_quieto:
	xor a			;4dc8
	ld (0f2c7h),a		;4dc9   ; no esta saltando
	call baja		;4dcc   ; cae si no hay suelo
	bit 6,(ix+015h)		;4dcf   ; dandose la vuelta
	ret nz			;4dd3
	ld a,(0f2b4h)		;4dd4   ; la figura de Thexder
	cp 014h		;4dd7   ; 14 y 15: las figuras de aterrizar
	ret c			;4dd9
	ld (ix+00bh),005h		;4dda   ; por que figura va
	set 2,(ix+006h)		;4dde
	ret			;4de2
arriba:
	call sube		;4de3   ; una fila mas arriba
	bit 4,(ix+001h)		;4de6   ; ha podido
	ret nz			;4dea
	ld a,(ix+000h)		;4deb   ; su clase
	dec a			;4dee
	ret z			;4def   ; el robot no se escurre por los lados
	ld l,(ix+017h)		;4df0   ; donde cae en la zona de juego
	ld h,(ix+018h)		;4df3   ; donde cae, la parte alta
	ld a,(0f2c5h)		;4df6   ; que lados hay libres
	bit 0,a		;4df9   ; un hueco a la izquierda?
	jr z,arriba_mira_derecha		;4dfb
	ex af,af'			;4dfd
	push hl			;4dfe
	dec hl			;4dff
	call alrededor_de		;4e00   ; lo que habria una columna a la izquierda
	call sube		;4e03   ; cabe por ahi?
	pop hl			;4e06
	bit 4,(ix+001h)		;4e07   ; sus marcas
	jr z,arriba_por_la_derecha		;4e0b
	ex af,af'			;4e0d
	ld (0f2c5h),a		;4e0e   ; que lados hay libres
	call mueve_izquierda		;4e11   ; a la izquierda
	ld a,002h		;4e14   ; 2: arriba a la izquierda
	ld (0f297h),a		;4e16   ; la direccion del mando, de 0 a 8
	ret			;4e19
arriba_por_la_derecha:
	ex af,af'			;4e1a
	ld (0f2c5h),a		;4e1b   ; que lados hay libres
arriba_mira_derecha:
	bit 1,a		;4e1e   ; un hueco a la derecha?
	jr z,arriba_topa		;4e20
	ex af,af'			;4e22
	inc hl			;4e23
	call alrededor_de		;4e24   ; lo que habria una columna a la derecha
	call sube		;4e27   ; una fila arriba
	bit 4,(ix+001h)		;4e2a   ; sus marcas
	jr z,arriba_no_cabe		;4e2e
	ex af,af'			;4e30
	ld (0f2c5h),a		;4e31   ; que lados hay libres
	call mueve_derecha		;4e34   ; a la derecha
	ld a,008h		;4e37   ; 8: arriba a la derecha
	ld (0f297h),a		;4e39   ; la direccion del mando, de 0 a 8
	ret			;4e3c
arriba_no_cabe:
	ex af,af'			;4e3d
arriba_topa:
	ld (0f2c5h),a		;4e3e   ; que lados hay libres
	ld a,(0e300h)		;4e41   ; la ficha de Thexder: su clase
	dec a			;4e44
	ret z			;4e45
	ld a,009h		;4e46   ; 9: ha topado
	ld (0f297h),a		;4e48   ; la direccion del mando, de 0 a 8
	ret			;4e4b
abajo_derecha:
	ld a,(ix+000h)		;4e4c   ; su clase
	dec a			;4e4f
	jp z,transforma		;4e50   ; el robot se transforma en avion
	ld a,(0f2c5h)		;4e53   ; que lados hay libres
	and 08ah		;4e56   ; derecha, abajo y la esquina
	cp 08ah		;4e58
	jr nz,abajo_derecha_roza		;4e5a
	call ve_a_la_derecha		;4e5c   ; las tres libres: en diagonal
	call baja		;4e5f   ; una fila abajo
	jr corrige_derecha		;4e62
abajo_derecha_roza:
	xor a			;4e64
	ld hl,0f2a4h		;4e65   ; lo que hizo Thexder en la vuelta anterior
	bit 3,(hl)		;4e68   ; bajo la vez anterior?
	jr z,abajo_derecha_baja		;4e6a
abajo_derecha_lado:
	bit 1,c		;4e6c   ; C no se ha cargado, a diferencia de la rutina gemela 0x4BEC: aqui vale lo que dejo la lectura de alrededor, que es lo mismo
	jr z,abajo_derecha_nada		;4e6e
	call ve_a_la_derecha		;4e70   ; a la derecha
	jr corrige_derecha		;4e73
abajo_derecha_nada:
	or a			;4e75
	ret nz			;4e76   ; ya se han probado los dos
	inc a			;4e77
abajo_derecha_baja:
	bit 3,c		;4e78
	jr z,abajo_derecha_otra		;4e7a
	call baja		;4e7c   ; una fila abajo
	jr corrige_derecha		;4e7f
abajo_derecha_otra:
	or a			;4e81
	ret nz			;4e82
	inc a			;4e83
	jr abajo_derecha_lado		;4e84
pisa_derecha:		; Lo mismo que pisa_izquierda, al otro lado
	ld a,(0f2c5h)		;4e86   ; que lados hay libres
	bit 1,a		;4e89   ; pared a la derecha
	jr z,pisa_derecha_cae		;4e8b
	bit 7,a		;4e8d   ; la esquina de abajo, libre
	jr nz,pisa_derecha_cae		;4e8f
	bit 3,a		;4e91   ; un pie en el suelo
	jr nz,corrige_derecha		;4e93
pisa_derecha_cae:
	call baja		;4e95   ; una fila abajo
corrige_derecha:
	ld a,(ix+000h)		;4e98   ; su clase
	cp 007h		;4e9b
	ret nz			;4e9d   ; solo el avion
	ld a,(0e315h)		;4e9e   ; lo que ha hecho Thexder en esta vuelta
	bit 5,a		;4ea1   ; fue a la derecha?
	jr z,corrige_a_abajo_2		;4ea3
	bit 3,a		;4ea5   ; y abajo: en diagonal, como se pidio
	ret nz			;4ea7
corrige_a_derecha:
	ld a,007h		;4ea8   ; 7: derecha
corrige_derecha_ya:
	ld (0f297h),a		;4eaa   ; la direccion del mando, de 0 a 8
	ret			;4ead
corrige_a_abajo_2:
	bit 3,a		;4eae
	jr z,corrige_a_derecha		;4eb0
	ld a,003h		;4eb2   ; 3: abajo
	jr corrige_derecha_ya		;4eb4
derecha:
	ld a,(0e300h)		;4eb6   ; la ficha de Thexder: su clase
	dec a			;4eb9
	jr nz,derecha_ya		;4eba   ; el avion
	ld a,(0f2c5h)		;4ebc   ; el robot, si no hay suelo...
	bit 3,a		;4ebf
	call nz,baja		;4ec1   ; ...cae
	bit 4,(ix+001h)		;4ec4   ; sus marcas
	jr z,derecha_ya		;4ec8
	call alrededor_abajo		;4eca   ; lo que tiene alrededor una fila mas abajo
derecha_ya:
	call ve_a_la_derecha		;4ecd   ; una columna
	bit 4,(ix+001h)		;4ed0   ; ha podido?
	jr nz,derecha_fin		;4ed4
	ld a,(0f2c5h)		;4ed6   ; hay un escalon: por arriba?
	bit 2,a		;4ed9
	jr z,derecha_fin		;4edb
	ex af,af'			;4edd
	call alrededor_arriba		;4ede   ; lo que habria alrededor una fila mas arriba
	ld a,(0f2c5h)		;4ee1   ; que lados hay libres
	bit 1,a		;4ee4   ; libre a la derecha?
	jr z,derecha_no_sube		;4ee6
	call ve_a_la_derecha		;4ee8   ; a la derecha
	call sube_ya		;4eeb   ; y arriba
	ld a,(ix+000h)		;4eee   ; su clase
	cp 007h		;4ef1
	ret nz			;4ef3   ; el avion sube en diagonal
	ld a,008h		;4ef4   ; 8: arriba a la derecha
	ld (0f297h),a		;4ef6   ; la direccion del mando, de 0 a 8
	ret			;4ef9
derecha_no_sube:
	ex af,af'			;4efa
	ld (0f2c5h),a		;4efb   ; que lados hay libres
derecha_fin:
	ex af,af'			;4efe
	ld a,(ix+000h)		;4eff   ; su clase
	dec a			;4f02
	jr nz,derecha_avion		;4f03
	ld (0f2c7h),a		;4f05   ; no esta saltando
	jp pisa_derecha		;4f08   ; cae si no pisa
derecha_avion:
	bit 4,(ix+001h)		;4f0b   ; sus marcas
	ret nz			;4f0f   ; ya se ha movido
	ex af,af'			;4f10
	bit 3,a		;4f11   ; hay sitio debajo?
	ret z			;4f13
	ex af,af'			;4f14
	call alrededor_abajo		;4f15   ; lo que habria una fila mas abajo
	ld a,(0f2c5h)		;4f18   ; que lados hay libres
	bit 1,a		;4f1b
	jr z,derecha_atascado		;4f1d
	call ve_a_la_derecha		;4f1f   ; a la derecha
	ex af,af'			;4f22
	ld (0f2c5h),a		;4f23   ; que lados hay libres
	call baja_ya		;4f26   ; y abajo
	ld a,(ix+000h)		;4f29   ; su clase
	cp 007h		;4f2c
	ret nz			;4f2e
	ld a,006h		;4f2f   ; 6: abajo a la derecha
	ld (0f297h),a		;4f31   ; la direccion del mando, de 0 a 8
	ret			;4f34
derecha_atascado:
	ex af,af'			;4f35
	ld (0f2c5h),a		;4f36   ; que lados hay libres
	ret			;4f39
arriba_derecha:
	ld a,(0f2c5h)		;4f3a   ; que lados hay libres
	ld c,a			;4f3d
	and 046h		;4f3e   ; derecha, arriba y la esquina
	cp 046h		;4f40
	jr nz,arriba_derecha_roza		;4f42
	call ve_a_la_derecha		;4f44   ; las tres libres: en diagonal
	call sube		;4f47   ; una fila arriba
	jr arriba_derecha_fin		;4f4a
arriba_derecha_roza:
	xor a			;4f4c
	ld hl,0f2a4h		;4f4d   ; lo que hizo Thexder en la vuelta anterior
	bit 2,(hl)		;4f50   ; subio la vez anterior?
	jr z,arriba_derecha_sube		;4f52
arriba_derecha_lado:
	bit 1,c		;4f54
	jr z,arriba_derecha_nada		;4f56
	call ve_a_la_derecha		;4f58   ; a la derecha
	ld a,(0e300h)		;4f5b   ; la ficha de Thexder: su clase
	dec a			;4f5e
	jr nz,arriba_derecha_fin		;4f5f   ; el avion
	bit 4,(ix+001h)		;4f61   ; sus marcas
	jr z,sigue_a_derecha		;4f65
	ld de,00001h		;4f67   ; el robot: desde una columna mas alla
	call alrededor_a		;4f6a
	call sube		;4f6d   ; sigue el salto
	jr arriba_derecha_fin		;4f70
arriba_derecha_nada:
	or a			;4f72
	jr nz,arriba_derecha_fin		;4f73   ; ya se han probado los dos
	inc a			;4f75
arriba_derecha_sube:
	push af			;4f76
	call sube		;4f77   ; el robot salta y el avion sube
	pop af			;4f7a
	bit 4,(ix+001h)		;4f7b   ; sus marcas
	jr z,arriba_derecha_otra		;4f7f
	jr arriba_derecha_fin		;4f81
arriba_derecha_otra:
	or a			;4f83
	jr nz,arriba_derecha_fin		;4f84
	inc a			;4f86
	jr arriba_derecha_lado		;4f87
arriba_derecha_fin:
	ld a,(0e300h)		;4f89   ; la ficha de Thexder: su clase
	cp 007h		;4f8c
	ret nz			;4f8e   ; solo el avion
	ld a,(0e315h)		;4f8f   ; lo que ha hecho Thexder en esta vuelta
	bit 5,a		;4f92   ; fue a la derecha?
	jr z,sigue_a_arriba_2		;4f94
	bit 2,a		;4f96   ; y arriba
	ret nz			;4f98
sigue_a_derecha:
	ld a,007h		;4f99   ; 7: derecha
sigue_derecha_ya:
	ld (0f297h),a		;4f9b   ; la direccion del mando, de 0 a 8
	ret			;4f9e
sigue_a_arriba_2:
	bit 2,a		;4f9f
	jr z,sigue_a_derecha		;4fa1
	ld a,005h		;4fa3   ; 5: arriba
	jr sigue_derecha_ya		;4fa5

; ----------------------------------------------------------------------
; ===== TRANSFORMARSE =====
; ----------------------------------------------------------------------
transforma:		; De robot a avion y al reves
	ld a,(0f2c5h)		;4fa7   ; que lados hay libres
	bit 3,a		;4faa   ; hay sitio debajo?
	jr z,transforma_ya		;4fac
	push af			;4fae
	call alrededor_abajo		;4faf   ; lo que hay una fila mas abajo
	call baja		;4fb2   ; y baja a ella
	pop af			;4fb5
	ld (0f2c5h),a		;4fb6   ; que lados hay libres
transforma_ya:
	ld a,004h		;4fb9
	ld (0f2c8h),a		;4fbb   ; por donde iba el giro
	res 6,(ix+015h)		;4fbe   ; deja de darse la vuelta
	ld a,(ix+00dh)		;4fc2   ; la clase que tiene que quedarle: 1, robot
	dec a			;4fc5
	jr nz,a_robot		;4fc6
	ld a,007h		;4fc8   ; sera la 7, avion
	bit 1,(ix+001h)		;4fca   ; mira a la izquierda?
	jr z,a_avion_derecha		;4fce
	ld hl,0556eh		;4fd0   ; cuatro figuras de robot a avion, a la izquierda
	jr empieza_a_transformarse		;4fd3
a_avion_derecha:
	ld hl,05573h		;4fd5
empieza_a_transformarse:
	ld (0e30eh),hl		;4fd8   ; sus figuras
	ld (ix+00dh),a		;4fdb   ; la clase al acabar
	ld (ix+000h),006h		;4fde   ; mientras tanto, clase 6
	ld a,001h		;4fe2
	ld (ix+00bh),a		;4fe4   ; por que figura va
	ld (ix+009h),a		;4fe7   ; vueltas hasta la figura siguiente
	inc a			;4fea   ; dos vueltas por figura
	ld (ix+00ah),a		;4feb   ; vueltas por figura
	ld (ix+00ch),005h		;4fee   ; cinco pasos
	call siguiente_dibujo_ya		;4ff2
	ld a,(ix+004h)		;4ff5   ; la figura que toca
	ld (0f2b4h),a		;4ff8   ; la figura de Thexder
	ld (ix+004h),004h		;4ffb   ; los dibujos de Thexder van siempre desde la letra 04
	set 3,(ix+006h)		;4fff
	pop hl			;5003   ; no vuelve a thexder_dispara
	jp thexder_a_la_pantalla		;5004   ; lo de siempre: situarlo y mirar enemigos
a_robot:
	ld a,(0f2c5h)		;5007   ; el robot es una fila mas alto: cabe?
	bit 3,a		;500a   ; libre por debajo
	jr nz,a_robot_cabe		;500c
	bit 2,a		;500e   ; libre por arriba
	jr z,rebota		;5010
	call sube		;5012   ; sube una fila
a_robot_cabe:
	ld a,001h		;5015   ; sera la clase 1, robot
	bit 1,(ix+001h)		;5017   ; sus marcas
	jr z,a_robot_derecha		;501b
	ld hl,05578h		;501d   ; figuras de avion a robot, a la izquierda
	jr empieza_a_transformarse		;5020
a_robot_derecha:
	ld hl,0557eh		;5022
	jr empieza_a_transformarse		;5025
rebota:		; No cabe el robot: media vuelta en el aire
	ld hl,0e315h		;5027   ; lo que ha hecho Thexder en esta vuelta
	bit 1,(hl)		;502a
	ret nz			;502c   ; ya la esta dando
	ld a,(0f2b5h)		;502d   ; el rumbo que quiere
	add a,004h		;5030   ; el rumbo contrario
	and 007h		;5032
	ld (0f2b5h),a		;5034   ; el rumbo que quiere
	ld (ix+009h),001h		;5037   ; vueltas hasta la figura siguiente
	set 1,(hl)		;503b   ; en la vuelta siguiente no se le hace caso al mando
	ret			;503d

; ----------------------------------------------------------------------
; ===== FIGURA, LASER Y ESCUDO =====
; ----------------------------------------------------------------------
anima_y_dispara:
	ld a,(ix+015h)		;503e   ; lo que ha hecho en esta vuelta
	bit 6,a		;5041   ; dandose la vuelta
	jr nz,anima		;5043
	bit 0,a		;5045   ; en el suelo
	jr z,anima		;5047
	res 2,(ix+006h)		;5049   ; en el aire no mueve las piernas
anima:
	ld a,(ix+000h)		;504d   ; su clase
	dec a			;5050
	jr nz,rumbo		;5051   ; el avion
	call siguiente_dibujo		;5053   ; siguiente figura del robot
	bit 3,(ix+006h)		;5056   ; ha cambiado?
	jp z,rumbo_acaba		;505a
	ld a,(ix+004h)		;505d   ; la figura nueva
	ld (0f2b4h),a		;5060   ; la figura de Thexder
	ld (ix+004h),004h		;5063   ; las letras son siempre las mismas
	jr rumbo_acaba		;5067
rumbo:
	ld de,01800h		;5069   ; no usa lo que carga: DE y BC se cambian por los otros
	ld bc,00020h		;506c
	exx			;506f
	ld a,(0f297h)		;5070   ; la direccion pedida
	ld hl,05482h		;5073   ; que rumbo es: de 0, derecha, a 7, contra el reloj
	ld d,000h		;5076
	ld e,a			;5078
	add hl,de			;5079
	ld a,(hl)			;507a
	cp 008h		;507b   ; 8: ninguna
	jr z,rumbo_gira		;507d
	ld b,a			;507f
	ld a,(0f2b5h)		;5080   ; ya iba hacia ahi
	cp b			;5083
	jr z,rumbo_gira		;5084
	bit 1,(ix+015h)		;5086   ; viene de rebotar: gira aunque sea media vuelta
	jr nz,rumbo_apunta		;508a
	sub b			;508c   ; cuantos octavos de vuelta hay
	jr nc,rumbo_mide		;508d
	neg		;508f
rumbo_mide:
	cp 003h		;5091   ; uno o dos: gira
	jr c,rumbo_apunta		;5093
	cp 006h		;5095   ; seis o siete: tambien, por el otro lado
	jr nc,rumbo_apunta		;5097
	set 7,(ix+015h)		;5099   ; de tres a cinco: se hace robot mirando al otro lado
	jr rumbo_gira		;509d
rumbo_apunta:
	ld a,b			;509f
	ld (0f2b5h),a		;50a0   ; el rumbo que quiere
	ld a,(0f2b5h)		;50a3
	ld b,a			;50a6
	ld a,(0f2b4h)		;50a7   ; el que lleva
	sub b			;50aa
	bit 2,a		;50ab   ; por que lado queda mas cerca
	jr nz,rumbo_suma		;50ad
	ld a,0ffh		;50af   ; contra el reloj es sumar
	jr rumbo_lado		;50b1
rumbo_suma:
	ld a,001h		;50b3
rumbo_lado:
	ld (0f2b6h),a		;50b5   ; a que lado gira
rumbo_gira:
	ld a,(0f2b4h)		;50b8   ; la figura de Thexder
	ld b,a			;50bb
	ld a,(0f2b5h)		;50bc   ; el rumbo que quiere
	cp b			;50bf
	jr z,rumbo_acaba		;50c0   ; ya esta en su rumbo
	ld a,(0f2c9h)		;50c2   ; un octavo de vuelta cada tres vueltas del juego
	or a			;50c5
	jr z,rumbo_un_octavo		;50c6
	dec a			;50c8
	ld (0f2c9h),a		;50c9   ; vueltas hasta girar otro octavo
	ret			;50cc
rumbo_un_octavo:
	ld a,002h		;50cd
	ld (0f2c9h),a		;50cf   ; vueltas hasta girar otro octavo
	ld a,(0f2b6h)		;50d2   ; a que lado gira
	add a,b			;50d5   ; al lado que toque
	and 007h		;50d6
	ld (0f2b4h),a		;50d8   ; las figuras 0 a 7 son los ocho rumbos
	set 3,(ix+006h)		;50db   ; hay que copiar sus dibujos
	res 1,(ix+015h)		;50df
	jr mira_botones		;50e3
rumbo_acaba:
	res 1,(ix+015h)		;50e5
mira_botones:
	ld de,0e901h		;50e9   ; las marcas de la primera ficha del laser
	ld a,(0f280h)		;50ec   ; los botones
	and 030h		;50ef
	cp 030h		;50f1
	bit 5,a		;50f3   ; boton B o SHIFT
	call z,pon_el_escudo		;50f5   ; el escudo
	bit 4,a		;50f8   ; boton A o espacio
	jr nz,sin_disparo		;50fa
	bit 6,(ix+015h)		;50fc   ; dandose la vuelta no dispara
	jr nz,sin_disparo		;5100
	ex de,hl			;5102
	set 7,(hl)		;5103   ; el laser, en marcha
	set 6,(hl)		;5105   ; de momento no se pinta
	push hl			;5107
	call apunta		;5108   ; a donde apunta
	pop hl			;510b
	bit 7,(hl)		;510c   ; no hay disparo
	ret z			;510e
	ld hl,0f2e8h		;510f   ; cuenta los disparos
	inc (hl)			;5112
	ld a,010h		;5113   ; cada 17...
	cp (hl)			;5115
	jr nc,suena_laser		;5116
	ld a,(0f2deh)		;5118   ; ...uno de energia menos
	add a,0ffh		;511b
	ld (0f2deh),a		;511d   ; la energia que hay que sumar o quitar en esta vuelta
	ld (hl),000h		;5120
suena_laser:
	ld a,002h		;5122   ; sonido 2: el laser
	jp suena		;5124   ; que suene
sin_disparo:
	ld hl,0e905h		;5127   ; el color del laser
	ld (hl),002h		;512a   ; verde
	ex de,hl			;512c
	res 7,(hl)		;512d   ; el laser, fuera
	inc hl			;512f
	inc hl			;5130
	ld (hl),0e0h		;5131   ; E0: por debajo de la pantalla
	ret			;5133

; ----------------------------------------------------------------------
; ===== LOS CUATRO MOVIMIENTOS =====
; ----------------------------------------------------------------------
ve_a_la_izquierda:
	bit 1,(ix+001h)		;5134   ; ya mira a la izquierda?
	jr nz,mueve_izquierda		;5138
	res 6,(ix+015h)		;513a
	call date_la_vuelta		;513e   ; empieza a darse la vuelta
	set 1,(ix+001h)		;5141   ; mira a la izquierda
	set 4,(ix+001h)		;5145
mueve_izquierda:
	ld a,(0f2c5h)		;5149   ; que lados hay libres
	bit 0,a		;514c   ; libre?
	ret z			;514e
	set 2,(ix+006h)		;514f   ; que mueva las piernas
	set 4,(ix+001h)		;5153   ; se ha movido
	set 4,(ix+015h)		;5157   ; a la izquierda
	bit 0,(ix+001h)		;515b   ; Thexder o un enemigo?
	jr z,columna_menos		;515f
	call pantalla_izquierda		;5161   ; Thexder mueve la pantalla
	ret z			;5164   ; la pantalla esta en el borde: se queda donde esta
columna_menos:
	call su_columna		;5165   ; la columna de la ficha
	dec hl			;5168
	call pon_columna		;5169   ; y se apunta
	ld hl,(0f2cdh)		;516c   ; donde cae en la zona de juego
	dec hl			;516f
	ld (0f2cdh),hl		;5170   ; donde cae en la zona de juego
	ret			;5173
pantalla_izquierda:		; La pantalla avanza una columna. Cero, si no puede
	ld hl,(0f2b1h)		;5174   ; columna de la izquierda de la pantalla
	ld a,h			;5177
	or l			;5178
	ret z			;5179   ; en la primera
	ld hl,(0f2b1h)		;517a   ; columna de la izquierda de la pantalla
	dec hl			;517d
	ld (0f2b1h),hl		;517e   ; columna de la izquierda de la pantalla
	ret			;5181
ve_a_la_derecha:
	bit 1,(ix+001h)		;5182   ; ya mira a la derecha?
	jr z,mueve_derecha		;5186
	res 6,(ix+015h)		;5188
	call date_la_vuelta		;518c   ; empieza a darse la vuelta
	res 1,(ix+001h)		;518f   ; mira a la derecha
	set 4,(ix+001h)		;5193
mueve_derecha:
	ld a,(0f2c5h)		;5197   ; que lados hay libres
	bit 1,a		;519a   ; libre?
	ret z			;519c
	set 2,(ix+006h)		;519d   ; que mueva las piernas
	set 4,(ix+001h)		;51a1   ; se ha movido
	set 5,(ix+015h)		;51a5   ; a la derecha
	bit 0,(ix+001h)		;51a9   ; Thexder o un enemigo?
	jr z,columna_mas		;51ad
	call pantalla_derecha		;51af
	ret c			;51b2   ; la pantalla esta en el final
columna_mas:
	call su_columna		;51b3   ; la columna de la ficha
	inc hl			;51b6
	call pon_columna		;51b7   ; y se apunta
	ld hl,(0f2cdh)		;51ba   ; donde cae en la zona de juego
	inc hl			;51bd
	ld (0f2cdh),hl		;51be   ; donde cae en la zona de juego
	ret			;51c1
pantalla_derecha:		; Acarreo, si no puede
	ld hl,(0f2b1h)		;51c2   ; columna de la izquierda de la pantalla
	ld a,(0f2d8h)		;51c5   ; el nivel, de 0 a 9
	cp 009h		;51c8   ; el ultimo nivel es mas corto
	jr z,pantalla_ultimo_nivel		;51ca
	dec h			;51cc   ; columnas de 256 en adelante
	jr nz,pantalla_derecha_ya		;51cd
	ld a,0beh		;51cf   ; 446: con las 32 de la pantalla se llega casi a las 480
	cp l			;51d1
	ret c			;51d2
pantalla_derecha_ya:
	or a			;51d3
	ld hl,(0f2b1h)		;51d4   ; columna de la izquierda de la pantalla
	inc hl			;51d7
	ld (0f2b1h),hl		;51d8   ; columna de la izquierda de la pantalla
	ret			;51db
pantalla_ultimo_nivel:
	ld a,h			;51dc
	or a			;51dd
	jr z,pantalla_ultimo_nivel_2		;51de
	scf			;51e0
	ret			;51e1
pantalla_ultimo_nivel_2:
	ld a,03ah		;51e2   ; en el nivel 10 solo hasta la 58
	cp l			;51e4
	jr nc,pantalla_derecha_ya		;51e5
	ret			;51e7
sube:		; Una fila arriba. El robot, saltando
	set 3,(ix+001h)		;51e8
	ld a,(ix+000h)		;51ec   ; su clase
	dec a			;51ef
	jp z,salta		;51f0   ; el robot
sube_2:
	ld a,(0f2c5h)		;51f3   ; que hay arriba
	bit 2,a		;51f6   ; techo
	ret z			;51f8
sube_ya:
	ld b,0ffh		;51f9   ; una fila menos
	ld de,0ffdch		;51fb   ; en la zona de juego son 36 letras
	set 4,(ix+001h)		;51fe   ; se ha movido
	set 2,(ix+015h)		;5202   ; hacia arriba
	bit 0,(ix+001h)		;5206   ; Thexder?
	jr z,apunta_la_fila		;520a
	ld a,(0f2b3h)		;520c   ; la pantalla esta en la primera fila
	or a			;520f
	jr z,apunta_la_fila		;5210
	ld a,(ix+014h)		;5212   ; en las ultimas filas la pantalla no se mueve
	cp 021h		;5215
	jr nc,apunta_la_fila		;5217
pantalla_en_vertical:
	ld a,(0f2b3h)		;5219   ; fila de arriba de la pantalla
	add a,b			;521c
	ld (0f2b3h),a		;521d   ; fila de arriba de la pantalla
apunta_la_fila:
	ld hl,(0f2cdh)		;5220   ; su direccion en la zona de juego
	add hl,de			;5223
	ld (0f2cdh),hl		;5224   ; donde cae en la zona de juego
	ld a,(ix+014h)		;5227   ; su fila
	add a,b			;522a
	ld (ix+014h),a		;522b   ; su fila
	ld a,(ix+002h)		;522e   ; y la Y de su sprite
	add a,b			;5231
	ld (ix+002h),a		;5232   ; su Y
	ret			;5235
baja:		; Una fila abajo, si no hay suelo
	res 3,(ix+001h)		;5236
	bit 3,(ix+015h)		;523a   ; en esta vuelta ya ha bajado
	ret nz			;523e
baja_mira:
	ld a,(0f2c5h)		;523f   ; que lados hay libres
	bit 3,a		;5242   ; libre por debajo?
	jr z,en_el_suelo		;5244
	ld a,(ix+014h)		;5246   ; su fila
	cp 02bh		;5249   ; la ultima fila del plano
	jr nc,en_el_suelo		;524b
baja_ya:
	ld b,001h		;524d   ; una fila mas
	ld de,00024h		;524f
	set 4,(ix+001h)		;5252   ; se ha movido
	set 3,(ix+015h)		;5256   ; hacia abajo
	bit 0,(ix+001h)		;525a   ; Thexder?
	jr z,apunta_la_fila		;525e
	ld a,(ix+000h)		;5260   ; su clase
	dec a			;5263
	jr nz,baja_pantalla		;5264   ; el avion
	bit 0,(ix+015h)		;5266   ; estaba en el suelo?
	call z,figura_de_salto		;526a   ; figura de caer
baja_pantalla:
	ld b,001h		;526d
	ld de,00024h		;526f
	ld a,(0f2b3h)		;5272   ; fila de arriba de la pantalla
	cp 017h		;5275   ; 23: las 21 filas de la pantalla llegan a la 44
	jr z,apunta_la_fila		;5277
	ld a,(ix+014h)		;5279   ; su fila
	cp 009h		;527c   ; arriba del todo la pantalla no se mueve
	jr c,apunta_la_fila		;527e
	jr pantalla_en_vertical		;5280
en_el_suelo:
	ld a,(ix+000h)		;5282   ; su clase
	dec a			;5285
	jr z,aterriza		;5286   ; el robot
ya_en_el_suelo:
	res 0,(ix+015h)		;5288   ; no esta en el aire
	ret			;528c
aterriza:
	ld a,(0f2b4h)		;528d   ; 14 o 15: ya estaba aterrizando
	sub 014h		;5290
	jr z,agachado		;5292
	dec a			;5294
	jr z,agachado		;5295
	ld a,(0e315h)		;5297   ; lo que ha hecho Thexder en esta vuelta
	bit 0,a		;529a   ; no venia del aire
	ret z			;529c
	bit 6,a		;529d   ; dandose la vuelta
	ret nz			;529f
	ld (ix+009h),004h		;52a0   ; cuatro vueltas agachado
	set 3,(ix+006h)		;52a4
	bit 1,(ix+001h)		;52a8   ; hacia que lado
	ld hl,0e304h		;52ac   ; su figura
	jr z,aterriza_derecha		;52af
	ld (hl),015h		;52b1   ; 21: agachado a la izquierda
	jr ya_en_el_suelo		;52b3
aterriza_derecha:
	ld (hl),014h		;52b5   ; 20: agachado a la derecha
	jr ya_en_el_suelo		;52b7
agachado:
	bit 6,(ix+015h)		;52b9   ; lo que ha hecho en esta vuelta
	ret nz			;52bd
	set 2,(ix+006h)		;52be   ; sigue la cuenta
	ld a,(ix+009h)		;52c2   ; vueltas hasta la figura siguiente
	dec a			;52c5
	ret nz			;52c6
	ld (ix+00bh),005h		;52c7   ; y vuelve a andar
	ret			;52cb
salta:
	ld a,(0f2c5h)		;52cc   ; que lados hay libres
	bit 2,a		;52cf   ; techo?
	jr z,salto_acaba		;52d1
	ld a,(ix+014h)		;52d3   ; y no esta en la primera fila
	or a			;52d6
	jr nz,salto_sigue		;52d7
salto_acaba:
	xor a			;52d9
	ld (0f2c7h),a		;52da   ; lo que le queda de salto: a cero
salto_cae:
	ld a,(0e301h)		;52dd   ; las marcas de Thexder
	bit 4,a		;52e0   ; se ha movido de lado: cae
	jp z,baja		;52e2   ; una fila abajo
	bit 1,a		;52e5   ; segun hacia donde mire
	jp z,pisa_derecha		;52e7
	jp pisa_izquierda		;52ea
salto_sigue:
	ld a,(0f2c7h)		;52ed   ; lo que le queda de salto
	or a			;52f0   ; lo que le queda de salto
	jr nz,salto_uno_menos		;52f1
	bit 0,(ix+015h)		;52f3   ; en el aire y sin salto: cae
	jr nz,salto_cae		;52f7
	call figura_de_salto		;52f9   ; figura de saltar
	ld a,00fh		;52fc   ; quince filas
	jr salto_apunta		;52fe
salto_uno_menos:
	dec a			;5300
salto_apunta:
	ld (0f2c7h),a		;5301   ; lo que le queda de salto
	jp sube_ya		;5304   ; una fila arriba
figura_de_salto:
	set 0,(ix+015h)		;5307   ; en el aire
	set 3,(ix+006h)		;530b
	bit 1,(ix+001h)		;530f   ; hacia que lado
	ld hl,0e304h		;5313   ; su figura
	jr nz,salto_izquierda		;5316
	ld (hl),00ch		;5318   ; 12: a la derecha
	ret			;531a
salto_izquierda:
	ld (hl),012h		;531b   ; 18: a la izquierda
	ret			;531d
date_la_vuelta:		; El robot pasa por cuatro figuras
	bit 6,(ix+015h)		;531e   ; ya esta en ello
	jr nz,vuelta_sigue_girando		;5322
	ld a,(ix+000h)		;5324   ; su clase
	dec a			;5327
	ret nz			;5328   ; el avion no
	bit 1,(ix+001h)		;5329   ; hacia donde va
	jr nz,vuelta_a_izquierda		;532d
	ld hl,0547ah		;532f   ; de izquierda a derecha
	jr vuelta_empieza		;5332
vuelta_a_izquierda:
	ld hl,0547eh		;5334   ; de derecha a izquierda
vuelta_empieza:
	ld (0e30eh),hl		;5337   ; sus figuras
	ld a,(0f2c8h)		;533a   ; por que paso iba, si estaba dando la contraria
	cp 005h		;533d
	jr c,vuelta_desde		;533f
	ld a,004h		;5341
vuelta_desde:
	ld b,a			;5343
	ld a,004h		;5344   ; empieza por ese, al reves
	sub b			;5346
	ld (0e30bh),a		;5347   ; por que paso va su figura
	set 6,(ix+015h)		;534a   ; dandose la vuelta
	ld (ix+00ah),001h		;534e   ; vueltas por figura
	ret			;5352
vuelta_sigue_girando:
	ld a,(0e30bh)		;5353   ; por que paso va su figura
	cp 004h		;5356   ; van las cuatro?
	jr nc,vuelta_acaba		;5358
	ld (0f2c8h),a		;535a   ; por donde iba el giro
	set 2,(ix+006h)		;535d   ; siguiente figura
	ret			;5361
vuelta_acaba:
	ld a,003h		;5362
	ld (0f2c8h),a		;5364   ; por donde iba el giro
	res 6,(hl)		;5367   ; ya mira al otro lado
	set 3,(ix+006h)		;5369
	call a_andar		;536d   ; y a andar
	ld (ix+004h),a		;5370   ; su dibujo
	ret			;5373
a_andar:		; Las seis figuras de andar, segun hacia donde mire
	bit 1,(ix+001h)		;5374   ; sus marcas
	jr z,a_andar_derecha		;5378
	ld a,00eh		;537a   ; 14: la primera a la izquierda
	ld hl,0546eh		;537c
	jr a_andar_pon		;537f
a_andar_derecha:
	ld a,008h		;5381   ; 8: la primera a la derecha
	ld hl,05474h		;5383
a_andar_pon:
	ld (0e30eh),hl		;5386   ; sus figuras
	ld (ix+00ah),001h		;5389   ; vueltas por figura
	ret			;538d

; ----------------------------------------------------------------------
; ===== QUE HAY ALREDEDOR =====
; ----------------------------------------------------------------------
alrededor_abajo:		; Lo que habria si estuviera una fila mas abajo
	ld de,00024h		;538e
	jr alrededor_a		;5391
alrededor_arriba:		; Una fila mas arriba
	ld de,0ffdch		;5393
alrededor_a:		; Desplazado DE letras
	ld hl,(0e317h)		;5396   ; donde cae en la zona de juego
	add hl,de			;5399
alrededor_de:		; En la direccion HL
	or a			;539a
	jr alrededor_ya		;539b   ; sin acarreo: esta dentro
alrededor:		; Un bit por cada lado libre: 0 izquierda, 1 derecha, 2 arriba, 3 abajo, 4 a 7 las esquinas
	call situa		;539d   ; donde esta
	ld hl,(0e317h)		;53a0   ; donde cae en la zona de juego
alrededor_ya:
	ld c,000h		;53a3   ; de momento, nada libre
	jp c,alrededor_guarda		;53a5   ; fuera de la pantalla
	ld a,(ix+000h)		;53a8   ; su clase
	cp 007h		;53ab
	jr nz,alrededor_robot		;53ad
	ld a,003h		;53af   ; el avion ocupa tres filas
	jr alrededor_izquierda		;53b1
alrededor_robot:
	ld a,004h		;53b3   ; el robot, cuatro
alrededor_izquierda:
	ld (0f2c4h),a		;53b5   ; cuantas filas ocupa Thexder
	push hl			;53b8
	ld a,(0f2c4h)		;53b9   ; cuantas filas ocupa Thexder
	dec a			;53bc
	ld b,a			;53bd
	dec hl			;53be   ; la columna de la izquierda
	ld a,(hl)			;53bf
alrededor_izquierda_fila:
	ld de,00024h		;53c0   ; la fila de abajo
	add hl,de			;53c3
	ld d,a			;53c4
	ld a,(hl)			;53c5
	or d			;53c6   ; junta todas: si algo no es cero, no cabe
	djnz alrededor_izquierda_fila		;53c7
	jr nz,alrededor_derecha		;53c9
	set 0,c		;53cb   ; izquierda libre
alrededor_derecha:
	pop hl			;53cd
	push hl			;53ce
	ld de,00003h		;53cf   ; la columna de la derecha
	add hl,de			;53d2
	ld a,(0f2c4h)		;53d3   ; cuantas filas ocupa Thexder
	dec a			;53d6
	ld b,a			;53d7
	ld a,(hl)			;53d8
alrededor_derecha_fila:
	ld de,00024h		;53d9
	add hl,de			;53dc
	ld d,a			;53dd
	ld a,(hl)			;53de
	or d			;53df
	djnz alrededor_derecha_fila		;53e0
	jr nz,alrededor_encima		;53e2
	set 1,c		;53e4   ; derecha libre
alrededor_encima:
	pop hl			;53e6
	push hl			;53e7
	ld a,(ix+014h)		;53e8   ; su fila
	or a			;53eb   ; en la primera fila, nada por arriba
	jr z,alrededor_debajo		;53ec
	ld b,002h		;53ee
	ld de,0ffdbh		;53f0   ; la esquina de arriba a la izquierda
	add hl,de			;53f3
	ld a,(hl)			;53f4
	or a			;53f5
	jr nz,alrededor_techo		;53f6
	set 4,c		;53f8   ; esquina de arriba a la izquierda
alrededor_techo:
	inc hl			;53fa
	ld a,(hl)			;53fb
alrededor_techo_letra:
	inc hl			;53fc
	ld d,a			;53fd
	ld a,(hl)			;53fe
	or d			;53ff
	djnz alrededor_techo_letra		;5400
	jr nz,alrededor_esquina		;5402
	set 2,c		;5404   ; arriba libre
alrededor_esquina:
	inc hl			;5406
	ld a,(hl)			;5407
	or a			;5408
	jr nz,alrededor_debajo		;5409
	set 6,c		;540b   ; esquina de arriba a la derecha
alrededor_debajo:
	pop hl			;540d
	ld a,(0f2c4h)		;540e   ; cuantas filas ocupa Thexder
	ld b,a			;5411
alrededor_baja:
	ld de,00024h		;5412   ; hasta la fila de debajo de los pies
	add hl,de			;5415
	djnz alrededor_baja		;5416
	ld b,002h		;5418
	dec hl			;541a   ; la esquina
	ld a,(hl)			;541b
	inc hl			;541c
	or a			;541d
	jr nz,alrededor_suelo		;541e
	set 5,c		;5420   ; esquina de abajo a la izquierda
alrededor_suelo:
	ld a,(hl)			;5422
alrededor_suelo_letra:
	inc hl			;5423
	ld d,a			;5424
	ld a,(hl)			;5425
	or d			;5426
	djnz alrededor_suelo_letra		;5427
	jr nz,alrededor_esquina_2		;5429
	set 3,c		;542b   ; abajo libre
alrededor_esquina_2:
	inc hl			;542d
	ld a,(hl)			;542e
	or a			;542f
	jr nz,alrededor_guarda		;5430
	set 7,c		;5432   ; esquina de abajo a la derecha
alrededor_guarda:
	ld a,c			;5434
	ld (0f2c5h),a		;5435   ; que lados hay libres
	ret			;5438
prepara_ficha:		; Dibujo, color, pasos, cuadros por paso, tamano y tabla de figuras, desde HL
	ld (ix+003h),d		;5439   ; su X
	ld (ix+002h),e		;543c   ; su Y
	ld a,(hl)			;543f   ; dibujo
	ld (ix+004h),a		;5440   ; su dibujo
	inc hl			;5443
	ld a,(hl)			;5444   ; color
	ld (ix+005h),a		;5445   ; su color
	inc hl			;5448
	ld a,(hl)			;5449   ; pasos
	ld (ix+00ch),a		;544a   ; cuantas figuras tiene
	inc hl			;544d
	ld a,(hl)			;544e   ; vueltas por paso
	ld (ix+00ah),a		;544f   ; vueltas por figura
	inc hl			;5452
	ld a,(hl)			;5453   ; alto y ancho
	ld (ix+016h),a		;5454   ; su alto y su ancho
	inc hl			;5457
	ld a,(hl)			;5458   ; la tabla de figuras
	ld (ix+00eh),a		;5459   ; sus figuras
	inc hl			;545c
	ld a,(hl)			;545d
	ld (ix+00fh),a		;545e   ; sus figuras, la parte alta
	set 7,(ix+001h)		;5461   ; en marcha
	ld (ix+00bh),001h		;5465   ; por que figura va
	ld (ix+009h),001h		;5469   ; vueltas hasta la figura siguiente
	ret			;546d

; ----------------------------------------------------------------------
; DATOS figuras_de_andar: Seis hacia la izquierda y seis hacia la derecha
;   0x546e..0x547a  (12 bytes)
DATA_figuras_de_andar:
	defb 00eh,00fh,010h,011h,012h,013h	; 546e
	defb 008h,009h,00ah,00bh,00ch,00dh	; 5474

; ----------------------------------------------------------------------
; DATOS figuras_de_girar: De izquierda a derecha y de derecha a izquierda
;   0x547a..0x5482  (8 bytes)
DATA_figuras_de_girar:
	defb 00bh,016h,017h,011h	; 547a
	defb 011h,017h,016h,00bh	; 547e

; ----------------------------------------------------------------------
; DATOS rumbo_por_direccion: Que rumbo es cada una de las nueve direcciones
;   del mando. 8: ninguno
;   0x5482..0x548b  (9 bytes)
DATA_rumbo_por_direccion:
	defb 005h,004h,003h,006h,008h,002h,007h,000h,001h	; 5482  .........

; ----------------------------------------------------------------------
; DATOS figuras_de_thexder: Donde esta cada una de las 29: ocho de avion, seis
;   de andar a cada lado, dos agachado, dos girando, cuatro cambiando de forma
;   y los restos
;   0x548b..0x54c5  (58 bytes)
DATA_figuras_de_thexder:
	defw 0c000h,0c0d8h,0c1b0h,0c168h,0c090h,0c318h,0c240h,0c288h	; 548b
	defw 0c558h,0c678h,0c798h,0c8b8h,0c9d8h,0caf8h,0c618h,0c738h	; 549b
	defw 0c858h,0c978h,0ca98h,0cbb8h,0cd38h,0cdf8h,0cc18h,0ccd8h	; 54ab
	defw 0c360h,0c438h,0c3f0h,0c4f8h,0ce58h	; 54bb

; ----------------------------------------------------------------------
; DATOS figuras_con_color: Las quince que llevan sus colores detras; las demas
;   usan los de la de antes, en espejo
;   0x54c5..0x54d4  (15 bytes)
DATA_figuras_con_color:
	defb 000h,001h,002h,007h,008h,009h,00ah,00bh,00ch,00dh,014h,016h,018h,019h,01ch	; 54c5  ...............

; ======================================================================
; CODIGO 0x54d4..0x556e  (154 bytes)
; ======================================================================


transformandose:		; Clase 6: mientras dura el cambio no se mueve
	ld a,(0e30bh)		;54d4   ; el ultimo paso?
	or a			;54d7
	jr z,transformado		;54d8
	call siguiente_dibujo_ya		;54da   ; siguiente figura
	bit 3,(ix+006h)		;54dd   ; si hay que cambiar de dibujo
	jp z,thexder_a_la_pantalla		;54e1
	ld a,(0e304h)		;54e4   ; su figura
	cp 018h		;54e7   ; el avion inclinado al empezar o al acabar
	jr z,figura_de_avion		;54e9
	cp 01ah		;54eb
	jr nz,figura_mira_robot		;54ed
figura_de_avion:
	ex af,af'			;54ef
	ld a,048h		;54f0   ; 72 bytes
	ld (0f2c6h),a		;54f2   ; bytes de la figura: 72 o 96
	ld (ix+016h),033h		;54f5   ; 3 x 3 letras
	ex af,af'			;54f9
	jr figura_pon		;54fa
figura_mira_robot:
	cp 019h		;54fc
	jr z,figura_de_robot		;54fe
	cp 01bh		;5500
	jr nz,figura_pon		;5502
figura_de_robot:
	ex af,af'			;5504
	ld a,060h		;5505   ; 96 bytes
	ld (0f2c6h),a		;5507   ; bytes de la figura: 72 o 96
	ld (ix+016h),043h		;550a   ; 3 de ancho y 4 de alto
	ex af,af'			;550e
figura_pon:
	ld (0f2b4h),a		;550f   ; la figura
	ld (0f2b5h),a		;5512   ; y el rumbo
	ld (ix+004h),004h		;5515   ; las letras no cambian
	push af			;5519
	push ix		;551a
	call despliega		;551c   ; otra vez la zona de juego
	call situa		;551f   ; donde cae en la pantalla
	pop ix		;5522
	pop af			;5524
	set 6,(ix+001h)		;5525   ; de letras
	ret			;5529
transformado:		; Ya es lo que tenia que ser
	ld (ix+00ch),006h		;552a   ; seis pasos, los de andar
	ld (ix+00ah),001h		;552e   ; vueltas por figura
	ld a,(0e30dh)		;5532   ; la clase nueva
	ld (0e300h),a		;5535   ; la ficha de Thexder: su clase
	dec a			;5538   ; avion
	jr nz,sale_volando		;5539
	call a_andar		;553b   ; el robot empieza a andar
	ld (0f2b4h),a		;553e   ; la figura de Thexder
transformado_fin:
	jp thexder_a_la_pantalla		;5541
sale_volando:
	call lee_mando		;5544   ; segun la direccion que se pulse
	ld a,(0f2b4h)		;5547   ; la figura de Thexder
	ld b,a			;554a
	ld a,(0f297h)		;554b   ; la direccion del mando, de 0 a 8
	or a			;554e
	jr z,sale_abajo_derecha		;554f   ; abajo a la izquierda
	cp 006h		;5551
	jr z,sale_abajo_izquierda		;5553   ; abajo a la derecha
	jr transformado_fin		;5555
sale_abajo_derecha:
	xor a			;5557
	or b			;5558
	jr nz,transformado_fin		;5559   ; solo si iba a la derecha
	ld a,007h		;555b   ; rumbo 7
sale_ya:
	ld (0f2b4h),a		;555d   ; la figura de Thexder
	ld (0f2b5h),a		;5560   ; el rumbo que quiere
	jr transformado_fin		;5563
sale_abajo_izquierda:
	ld a,004h		;5565   ; solo si iba a la izquierda
	cp b			;5567
	jr nz,transformado_fin		;5568
	ld a,005h		;556a   ; rumbo 5
	jr sale_ya		;556c

; ----------------------------------------------------------------------
; DATOS figuras_de_transformarse: De robot a avion, a la izquierda y a la
;   derecha; de avion a robot, a la izquierda y a la derecha
;   0x556e..0x5584  (22 bytes)
DATA_figuras_de_transformarse:
	defb 000h,00eh,01bh,01ah,004h,000h,008h,019h,018h,000h,000h,004h,01ah,01bh,00eh,00eh	; 556e  ................
	defb 000h,000h,018h,019h,008h,008h	; 557e

; ======================================================================
; CODIGO 0x5584..0x573c  (440 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== ANIMACION =====
; ----------------------------------------------------------------------
siguiente_dibujo:		; Solo si la ficha lo pide
	ld c,(ix+006h)		;5584   ; si hay que cambiar de dibujo
	bit 6,c		;5587   ; los de Thexder van por otro lado
	ret nz			;5589
	bit 2,c		;558a   ; pide cambiar?
	jr nz,siguiente_dibujo_ya		;558c
	ret			;558e
siguiente_dibujo_ya:
	dec (ix+009h)		;558f   ; vueltas hasta la figura siguiente
	ret nz			;5592   ; todavia no
	ld a,(ix+00ah)		;5593   ; vueltas por figura
	ld (ix+009h),a		;5596   ; vueltas hasta la figura siguiente
	set 3,(ix+006h)		;5599   ; que se note el cambio
	ld a,(ix+00bh)		;559d   ; que paso es
	ld e,a			;55a0
	ld d,000h		;55a1
	ld l,(ix+00eh)		;55a3   ; sus figuras
	ld h,(ix+00fh)		;55a6   ; sus figuras, la parte alta
	add hl,de			;55a9   ; su dibujo, en la tabla
	ld a,(hl)			;55aa
	ld c,(ix+001h)		;55ab   ; sus marcas
	bit 6,c		;55ae   ; los enemigos cuentan desde el principio de sus letras
	jr z,dibujo_segun_lado		;55b0
	bit 0,c		;55b2   ; Thexder, no
	jr nz,dibujo_segun_lado		;55b4
	ld e,(ix+01dh)		;55b6   ; su tipo
	ld hl,0eea0h		;55b9   ; en que letra empieza su tipo
	add hl,de			;55bc
	ld b,(hl)			;55bd
	add a,b			;55be
dibujo_segun_lado:
	ex af,af'			;55bf
	ld a,(ix+011h)		;55c0   ; como se mueve
	cp 008h		;55c3   ; los que andan de las maneras 6 y 8 miran a donde van
	jr z,dibujo_segun_lado_2		;55c5
	cp 006h		;55c7
	jr nz,dibujo_igual		;55c9
dibujo_segun_lado_2:
	ld a,(ix+008h)		;55cb   ; su rumbo
	cp 007h		;55ce   ; hacia la derecha
	jr nz,dibujo_igual		;55d0
	ex af,af'			;55d2
	add a,004h		;55d3   ; el dibujo que sigue
	jr dibujo_pon		;55d5
dibujo_igual:
	ex af,af'			;55d7
dibujo_pon:
	ld (ix+004h),a		;55d8   ; su dibujo
	ld a,(ix+00bh)		;55db   ; por que figura va
	inc a			;55de   ; un paso mas
	ld (ix+00bh),a		;55df   ; por que figura va
	cp (ix+00ch)		;55e2   ; era el ultimo?
	ret c			;55e5
	ld (ix+00bh),000h		;55e6   ; vuelta a empezar
	ret			;55ea
fuera_el_que_salga:		; Apaga el trozo de laser que se sale de la zona de juego, y no vuelve a quien llama
	ld a,(ix+002h)		;55eb   ; su Y
	dec a			;55ee
	cp 098h		;55ef   ; por debajo de la fila 152
	jr c,mira_su_x		;55f1
	cp 0f7h		;55f3   ; y sin llegar a asomar por arriba
	jr c,apaga_y_vuelve		;55f5
mira_su_x:
	ld a,(ix+003h)		;55f7   ; su X
	cp 0f7h		;55fa   ; por la derecha
	ret c			;55fc
apaga_y_vuelve:
	res 7,(ix+001h)		;55fd
	pop hl			;5601   ; tira la vuelta
	ret			;5602

; ----------------------------------------------------------------------
; ===== ENERGIA, ESCUDO Y PUNTOS =====
; ----------------------------------------------------------------------
mira_golpes:		; Las letras que ocupa Thexder y, si es robot, las que pisa: un enemigo o un suelo que hace daño quitan uno de energia por vuelta. Tener un enemigo al lado no quita nada
	ld ix,0e300h		;5603   ; la ficha de Thexder: su clase
	ld l,(ix+017h)		;5607   ; donde cae en la zona de juego
	ld h,(ix+018h)		;560a   ; donde cae, la parte alta
	ld de,00021h		;560d   ; de la ultima letra de una fila a la primera de la siguiente
	ld a,(ix+016h)		;5610   ; su alto y su ancho
	cp 043h		;5613   ; alto y ancho del robot
	jr nz,golpes_avion		;5615
	ld a,(ix+000h)		;5617   ; su clase
	dec a			;561a   ; ya transformado
	jr z,golpes_robot		;561b
	ld c,004h		;561d   ; cuatro filas
	jr golpes_fila		;561f
golpes_robot:
	ld c,005h		;5621   ; el robot, tambien la fila que pisa
	jr golpes_fila		;5623
golpes_avion:
	ld c,003h		;5625
golpes_fila:
	ld b,003h		;5627
golpes_letra:
	ld a,(hl)			;5629
	cp 001h		;562a   ; 1: el suelo que hace daño
	jr nz,golpes_enemigo		;562c
	ld a,010h		;562e   ; cuenta como un enemigo
golpes_enemigo:
	inc hl			;5630
	and 0f0h		;5631   ; de la 10 en adelante son enemigos
	jr nz,golpeado		;5633
	djnz golpes_letra		;5635
	add hl,de			;5637
	dec c			;5638
	jr nz,golpes_fila		;5639
	ld a,0ffh		;563b   ; nada: fuera el dibujo del escudo
	ld (0eed0h),a		;563d   ; los sprites del escudo
	ret			;5640
golpeado:
	ld a,(0f2ddh)		;5641   ; lo que queda de escudo
	or a			;5644
	jr z,golpe_sin_escudo		;5645   ; sin escudo
	call gasta_escudo		;5647   ; con escudo, se gasta un poco mas deprisa
	jr golpe_suena		;564a
golpe_sin_escudo:
	ld a,(0f2deh)		;564c   ; la energia que hay que sumar o quitar en esta vuelta
	add a,0ffh		;564f   ; uno de energia menos
	ld (0f2deh),a		;5651   ; la energia que hay que sumar o quitar en esta vuelta
	ld a,0ffh		;5654
	ld (0eed0h),a		;5656   ; los sprites del escudo
	ld hl,(0f2d4h)		;5659   ; la energia que quedaba
	ld a,l			;565c
	or h			;565d
	ld a,(0f281h)		;565e   ; las marcas de la partida: bit 1, se acabo; bit 6, los diez niveles; bit 7, boton suelto
	jr nz,golpe_apunta		;5661
	set 1,a		;5663   ; no quedaba: fin
golpe_apunta:
	ld (0f281h),a		;5665   ; las marcas de la partida: bit 1, se acabo; bit 6, los diez niveles; bit 7, boton suelto
golpe_suena:
	ld a,(0f2ddh)		;5668   ; lo que queda de escudo
	or a			;566b
	jr nz,golpe_con_escudo		;566c
	ld a,004h		;566e   ; sonido 4: el golpe
	jr suena_y_escudo		;5670
golpe_con_escudo:
	ld a,007h		;5672   ; sonido 7: contra el escudo
suena_y_escudo:
	call suena		;5674   ; que suene
	ld ix,0eed0h		;5677   ; los sprites del escudo
	ld a,(0e316h)		;567b   ; su tamano
	cp 043h		;567e   ; el robot es mas alto
	jr nz,suena_y_escudo_2		;5680
	ld c,000h		;5682
	jr pon_sitio_del_escudo		;5684
suena_y_escudo_2:
	ld c,0fch		;5686   ; el avion: los sprites, cuatro puntos mas arriba
pon_sitio_del_escudo:
	ld a,(0f2ddh)		;5688   ; lo que queda de escudo
	or a			;568b
	ret z			;568c   ; sin escudo no se dibuja
	ld a,(0f281h)		;568d   ; las marcas de la partida: bit 1, se acabo; bit 6, los diez niveles; bit 7, boton suelto
	bit 1,a		;5690   ; ya esta muerto
	ret nz			;5692
	call y_en_puntos		;5693   ; su Y en puntos
	add a,c			;5696
	ld (ix+000h),a		;5697   ; los dos de arriba
	ld (ix+008h),a		;569a   ; su rumbo
	add a,010h		;569d   ; 16 puntos mas abajo, los otros
	ld (ix+004h),a		;569f   ; su dibujo
	ld (ix+00ch),a		;56a2   ; cuantas figuras tiene
	ret			;56a5
y_en_puntos:		; La fila de Thexder en la pantalla, por ocho
	ld a,(0f2b3h)		;56a6   ; fila de arriba de la pantalla
	ld b,a			;56a9
	ld a,(0e314h)		;56aa   ; la fila de Thexder
	sub b			;56ad
	add a,a			;56ae
	add a,a			;56af
	add a,a			;56b0
	ret			;56b1
pinta_puntos:
	ld de,03ae7h		;56b2   ; tabla de nombres, fila 23
	ld hl,0f285h		;56b5   ; las cifras mas altas
pinta_ocho_cifras:
	ex de,hl			;56b8
	call 00053h		;56b9   ; BIOS SETWRT - Enables VDP to write
	ex de,hl			;56bc
	ld b,004h		;56bd   ; cuatro bytes, dos cifras cada uno
	ld a,(00007h)		;56bf
	ld c,a			;56c2
pinta_par:
	ld a,(hl)			;56c3
	rrca			;56c4   ; la cifra alta
	rrca			;56c5
	rrca			;56c6
	rrca			;56c7
	and 00fh		;56c8
	add a,030h		;56ca
	out (c),a		;56cc   ; al VDP
	ld a,(hl)			;56ce
	and 00fh		;56cf   ; la baja
	add a,030h		;56d1
	out (c),a		;56d3
	dec hl			;56d5
	djnz pinta_par		;56d6
	ret			;56d8
puntos_al_tope:		; Mas de ocho cifras: se queda en 99999999
	ld de,0f286h		;56d9   ; el record
	ld hl,05780h		;56dc
	ld bc,00004h		;56df
	ldir		;56e2
	ret			;56e4
mira_record:
	ld de,0f282h		;56e5   ; los puntos, en decimal
	ld hl,0f286h		;56e8   ; el record
	ld b,004h		;56eb
	and a			;56ed   ; de menos a mas importante
mira_record_cifra:
	ld a,(de)			;56ee
	sbc a,(hl)			;56ef
	inc hl			;56f0
	inc de			;56f1
	djnz mira_record_cifra		;56f2
	jr c,pinta_record		;56f4   ; no lo supera
	ld hl,0f282h		;56f6   ; si: los puntos pasan a ser el record
	ld de,0f286h		;56f9   ; el record
	ld bc,00004h		;56fc
	ldir		;56ff
	ret			;5701
pinta_record:
	ld de,03a50h		;5702   ; en la portada, fila 18
	ld hl,0f289h		;5705   ; las dos cifras mas altas del record
	call pinta_ocho_cifras		;5708
	ld a,030h		;570b   ; el cero de la derecha, que siempre esta
	out (c),a		;570d
	ret			;570f
suma_puntos:		; A = 0 a 16, la entrada de la tabla de puntos
	add a,a			;5710   ; cuatro bytes por entrada
	add a,a			;5711
	ld c,a			;5712
	ld b,000h		;5713
	ld hl,0573ch		;5715
	add hl,bc			;5718
	ld de,0f282h		;5719   ; los puntos, en decimal
	ld a,(de)			;571c
	add a,(hl)			;571d
	daa			;571e   ; en decimal
	ld (de),a			;571f
	inc de			;5720
	inc hl			;5721
	ld a,(de)			;5722
	adc a,(hl)			;5723   ; y lo que se lleva
	daa			;5724
	ld (de),a			;5725
	inc de			;5726
	inc hl			;5727
	ld a,(de)			;5728
	adc a,(hl)			;5729
	daa			;572a
	ld (de),a			;572b
	inc de			;572c
	inc hl			;572d
	ld a,(de)			;572e
	adc a,(hl)			;572f
	daa			;5730
	push de			;5731
	push af			;5732
	call c,puntos_al_tope		;5733   ; se ha pasado
	pop af			;5736
	pop de			;5737
	ld (de),a			;5738
	jp pinta_puntos		;5739

; ----------------------------------------------------------------------
; DATOS tabla_de_puntos: Diecisiete premios en decimal, el byte bajo primero;
;   el marcador les pone un cero detras: 10, 100, 160, 200... 10000 y 100000
;   0x573c..0x5780  (68 bytes)
DATA_tabla_de_puntos:
	defb 001h,000h,000h,000h	; 573c
	defb 010h,000h,000h,000h	; 5740
	defb 016h,000h,000h,000h	; 5744
	defb 020h,000h,000h,000h	; 5748
	defb 030h,000h,000h,000h	; 574c
	defb 040h,000h,000h,000h	; 5750
	defb 050h,000h,000h,000h	; 5754
	defb 070h,000h,000h,000h	; 5758
	defb 000h,001h,000h,000h	; 575c
	defb 050h,001h,000h,000h	; 5760
	defb 000h,002h,000h,000h	; 5764
	defb 000h,003h,000h,000h	; 5768
	defb 000h,004h,000h,000h	; 576c
	defb 000h,005h,000h,000h	; 5770
	defb 000h,007h,000h,000h	; 5774
	defb 000h,010h,000h,000h	; 5778
	defb 000h,000h,001h,000h	; 577c

; ----------------------------------------------------------------------
; DATOS puntos_maximos: 99999999
;   0x5780..0x5784  (4 bytes)
DATA_puntos_maximos:
	defb 099h,099h,099h,099h	; 5780

; ======================================================================
; CODIGO 0x5784..0x5880  (252 bytes)
; ======================================================================


suma_con_signo:		; Suma C, de -128 a 127, a la palabra HL, entre 0 y 500, y la pinta
	ld e,(hl)			;5784
	inc hl			;5785
	ld d,(hl)			;5786
	dec hl			;5787
	ex de,hl			;5788
	bit 7,c		;5789   ; resta?
	jr nz,resta_c		;578b
	ld b,000h		;578d
	add hl,bc			;578f
	or a			;5790
	push hl			;5791
	ld bc,001f4h		;5792   ; 500 es el maximo
	sbc hl,bc		;5795
	bit 7,h		;5797
	pop hl			;5799
	jr nz,pinta_valor		;579a
	ld hl,001f4h		;579c   ; se queda en 500
	jr pinta_valor		;579f
resta_c:
	ld b,0ffh		;57a1
	add hl,bc			;57a3
	bit 7,h		;57a4
	jr z,pinta_valor		;57a6
	ld hl,00000h		;57a8   ; no baja de cero
pinta_valor:
	ex de,hl			;57ab   ; lo guarda
	ld (hl),e			;57ac
	inc hl			;57ad
	ld (hl),d			;57ae
	ex de,hl			;57af
	ld c,000h		;57b0
	ld de,00064h		;57b2   ; las centenas
	or a			;57b5
pinta_centenas:
	sbc hl,de		;57b6   ; cuantas veces cabe
	jr c,pinta_centenas_ya		;57b8
	inc c			;57ba
	jr pinta_centenas		;57bb
pinta_centenas_ya:
	add hl,de			;57bd
	ld a,030h		;57be
	add a,c			;57c0
	exx			;57c1   ; HL alternativo: donde se pinta
	call escribe_vram		;57c2   ; a la pantalla
	inc hl			;57c5
	exx			;57c6
	ld a,l			;57c7
	exx			;57c8
	call pinta_dos_cifras		;57c9   ; y las dos que quedan
	ret			;57cc
pinta_barra:		; La barra de energia: 18 letras, cien puntos
	ld hl,0ead8h		;57cd   ; la zona de juego: 21 filas de 36 letras
	ld de,0ead9h		;57d0   ; la zona de juego, desplazada una letra
	ld (hl),05ch		;57d3   ; letra de barra vacia
	ld bc,00012h		;57d5
	ldir		;57d8
	ld hl,(0f2d4h)		;57da   ; la energia
	ld bc,00064h		;57dd   ; solo llega a cien
	or a			;57e0
	sbc hl,bc		;57e1
	jr c,barra_poca		;57e3
	ld a,064h		;57e5
	jr barra_mide		;57e7
barra_poca:
	add hl,bc			;57e9
	ld a,l			;57ea
barra_mide:
	ld hl,0ead8h		;57eb   ; la zona de juego: 21 filas de 36 letras
	ld b,a			;57ee
	srl a		;57ef   ; por 1,5: ocho puntos por letra
	add a,b			;57f1
	cp 01dh		;57f2   ; menos de 29: solo rojo
	jr nc,barra_amarilla		;57f4
	ex af,af'			;57f6
	ld a,080h		;57f7   ; el color de la punta
	ex af,af'			;57f9
	call entre_ocho		;57fa
	ld a,03ch		;57fd
	call pinta_tramo		;57ff   ; letras rojas enteras
	jp pinta_punta		;5802
barra_amarilla:
	ld b,004h		;5805   ; cuatro letras rojas
	ex af,af'			;5807
	ld a,03ch		;5808
	or a			;580a
	call pinta_tramo		;580b
	ex af,af'			;580e
	sub 01dh		;580f
	cp 02bh		;5811   ; menos de 72: rojo y amarillo
	jr nc,barra_verde		;5813
	ex af,af'			;5815   ; punta amarilla
	ld a,0b0h		;5816
	ex af,af'			;5818
	call entre_ocho		;5819
	ld a,03eh		;581c   ; letras amarillas
	call pinta_tramo		;581e
	jp pinta_punta		;5821
barra_verde:
	ld b,005h		;5824   ; cinco letras amarillas
	ex af,af'			;5826
	ld a,03eh		;5827
	or a			;5829
	call pinta_tramo		;582a
	ex af,af'			;582d
	sub 02bh		;582e
	ex af,af'			;5830   ; punta verde
	ld a,020h		;5831
	ex af,af'			;5833
	call entre_ocho		;5834
	ld a,03dh		;5837   ; letras verdes
	call pinta_tramo		;5839
	jp pinta_punta		;583c
entre_ocho:		; B, letras enteras, y C, puntos sueltos. Acarreo si no hay ninguna entera
	ld b,a			;583f
	and 007h		;5840   ; los tres bits bajos
	ld c,a			;5842
	srl b		;5843   ; lo demas, entre ocho
	srl b		;5845
	srl b		;5847
	xor a			;5849
	or b			;584a   ; cero letras enteras?
	ret nz			;584b
	scf			;584c   ; acarreo: ninguna
	ret			;584d
pinta_tramo:		; B letras iguales
	ret c			;584e
pinta_tramo_letra:
	ld (hl),a			;584f
	inc hl			;5850
	djnz pinta_tramo_letra		;5851
	ret			;5853
pinta_punta:
	ld a,c			;5854   ; la ultima letra se dibuja con los puntos que sobran
	exx			;5855
	ld c,a			;5856
	ld b,000h		;5857
	ld hl,05880h		;5859
	add hl,bc			;585c
	ld a,(hl)			;585d
	ld hl,012dah		;585e
	ld bc,00004h		;5861   ; cuatro de las lineas de la letra 5B
	call llena_vram		;5864   ; todas iguales
	ex af,af'			;5867
	ld hl,032dah		;5868
	ld bc,00004h		;586b   ; y su color
	call llena_vram		;586e   ; todas iguales
	exx			;5871
	ld (hl),05bh		;5872   ; en su sitio
	ld hl,0ead8h		;5874   ; la zona de juego: 21 filas de 36 letras
	ld de,03aa8h		;5877   ; la fila 21
	ld bc,00012h		;587a
	jp ram_a_vram		;587d   ; a la VRAM

; ----------------------------------------------------------------------
; DATOS puntas_de_barra: De nada a siete puntos encendidos por la izquierda
;   0x5880..0x5888  (8 bytes)
DATA_puntas_de_barra:
	defb 000h,080h,0c0h,0e0h,0f0h,0f8h,0fch,0feh	; 5880  ........

; ======================================================================
; CODIGO 0x5888..0x58d8  (80 bytes)
; ======================================================================


gasta_escudo:
	ld a,(0f2ddh)		;5888   ; lo que queda de escudo
	dec a			;588b   ; se acaba
	jr z,escudo_apagado		;588c
gasta_escudo_uno:
	dec a			;588e
	ld (0f2ddh),a		;588f   ; lo que queda de escudo
	ld b,a			;5892
	push bc			;5893
	srl a		;5894   ; ocho unidades por letra
	srl a		;5896
	srl a		;5898
	ld c,a			;589a
	ld a,008h		;589b
	sub c			;589d
	ld hl,03ac0h		;589e
	ld e,a			;58a1
	ld d,000h		;58a2
	add hl,de			;58a4
	ex de,hl			;58a5
	ld hl,058d8h		;58a6   ; una letra llena y otra vacia
	ld bc,00002h		;58a9
	call ram_a_vram		;58ac   ; a la VRAM
	pop bc			;58af   ; los puntos de la que esta a medias
	ld a,b			;58b0
	and 007h		;58b1
	ld hl,05960h		;58b3   ; cuatro lineas de la letra 5E
	ld c,a			;58b6
	ld b,000h		;58b7
	add hl,bc			;58b9
	ld a,(hl)			;58ba
	ld bc,00004h		;58bb
	ld hl,012f2h		;58be
	call llena_vram		;58c1   ; todas iguales
	ld a,(0f2ddh)		;58c4   ; lo que queda de escudo
	or a			;58c7
	jr z,escudo_apagado		;58c8   ; se ha acabado
	ret			;58ca
escudo_apagado:
	ld hl,058dah		;58cb   ; "FF", detras de la O: SHIELD OFF
pinta_dos_letras:
	ld de,03ad2h		;58ce   ; fila 22, columna 18
	ld bc,00002h		;58d1
	call ram_a_vram		;58d4   ; a la VRAM
	ret			;58d7

; ----------------------------------------------------------------------
; DATOS letras_del_escudo: Llena y vacia; "FF", y "N" con un hueco: SHIELD OFF
;   y SHIELD ON
;   0x58d8..0x58de  (6 bytes)
DATA_letras_del_escudo:
	defb 000h,05eh	; 58d8
	defb 046h,046h	; 58da
	defb 04eh,000h	; 58dc

; ======================================================================
; CODIGO 0x58de..0x5960  (130 bytes)
; ======================================================================


pon_el_escudo:		; Gasta 10 de energia
	push af			;58de
	ld a,(0f2ddh)		;58df   ; lo que queda de escudo
	cp 010h		;58e2   ; todavia queda escudo
	jr nc,sin_escudo		;58e4
	ld hl,(0f2d4h)		;58e6   ; la energia
	ld a,h			;58e9   ; tiene 256 o mas
	or a			;58ea
	jr nz,escudo_puesto		;58eb
	ld a,013h		;58ed   ; con menos de 20 no se puede
	cp l			;58ef
	jr c,escudo_puesto		;58f0
sin_escudo:
	pop af			;58f2
	ret			;58f3
escudo_puesto:
	push de			;58f4
	ld a,006h		;58f5   ; sonido 6
	call suena		;58f7   ; que suene
	ld a,0f6h		;58fa   ; -10
	call cambia_energia		;58fc   ; a la barra
	ld a,048h		;58ff   ; 72 unidades
	ld (0f2eah),a		;5901   ; en este nivel ya se ha usado
	ld (0f2ddh),a		;5904   ; lo que queda de escudo
	ld hl,03ac1h		;5907
	ld bc,00009h		;590a   ; nueve letras de barra llena
	ld a,05dh		;590d
	call llena_vram		;590f   ; todas iguales
	ld hl,058dch		;5912   ; "N", detras de la O: SHIELD ON
	call pinta_dos_letras		;5915
	ld a,006h		;5918
	call suena		;591a   ; que suene
	pop de			;591d
	pop af			;591e
	ret			;591f
escudo_con_el_tiempo:
	ld a,(0f2cah)		;5920   ; la cuenta de vueltas del juego
	and 007h		;5923   ; una unidad cada ocho vueltas
	cp 007h		;5925
	jr nz,avisa_del_escudo		;5927
	ld a,(0f2ddh)		;5929   ; lo que queda de escudo
	call gasta_escudo_uno		;592c
avisa_del_escudo:
	ld a,(0f2ddh)		;592f   ; lo que queda de escudo
	cp 00ah		;5932   ; menos de 10
	jr c,avisa_deprisa		;5934
	cp 014h		;5936   ; menos de 20
	jr c,avisa_medio		;5938
	cp 01eh		;593a   ; menos de 30
	jr c,avisa_despacio		;593c
	ret			;593e
avisa_deprisa:
	ld a,(0f2cah)		;593f   ; la cuenta de vueltas del juego
	and 003h		;5942
	cp 003h		;5944   ; cada cuatro vueltas
	ret nz			;5946
	jr avisa_suena		;5947
avisa_medio:
	ld a,(0f2cah)		;5949   ; la cuenta de vueltas del juego
	and 007h		;594c
	cp 007h		;594e   ; cada ocho
	ret nz			;5950
	jr avisa_suena		;5951
avisa_despacio:
	ld a,(0f2cah)		;5953   ; la cuenta de vueltas del juego
	and 00fh		;5956
	cp 00fh		;5958   ; cada dieciseis
	ret nz			;595a
avisa_suena:
	ld a,006h		;595b   ; sonido 6, el mismo de ponerlo
	jp suena		;595d   ; que suene

; ----------------------------------------------------------------------
; DATOS puntas_del_escudo: Encendidos por la derecha
;   0x5960..0x5968  (8 bytes)
DATA_puntas_del_escudo:
	defb 000h,001h,003h,007h,00fh,01fh,03fh,07fh	; 5960  ......?.

; ======================================================================
; CODIGO 0x5968..0x5a16  (174 bytes)
; ======================================================================


cambia_energia:		; Suma A, con signo, a la energia
	or a			;5968
	ret z			;5969   ; nada que hacer
	bit 7,a		;596a
	call z,mira_tope		;596c   ; si suma, no puede pasar del tope
	ld hl,03abbh		;596f   ; detras de la barra
	exx			;5972
	ld hl,0f2d4h		;5973   ; la energia
	ld c,a			;5976
	call suma_con_signo		;5977
	call pinta_barra		;597a   ; la barra
	ld hl,(0f2d4h)		;597d   ; la energia
	ld a,l			;5980   ; se ha quedado a cero?
	or h			;5981
	ld a,(0f281h)		;5982   ; las marcas de la partida: bit 1, se acabo; bit 6, los diez niveles; bit 7, boton suelto
	jr nz,energia_apunta		;5985
	set 1,a		;5987   ; fin de la partida
energia_apunta:
	ld (0f281h),a		;5989   ; las marcas de la partida: bit 1, se acabo; bit 6, los diez niveles; bit 7, boton suelto
	xor a			;598c   ; ya esta aplicado
	ret			;598d
mira_tope:
	push af			;598e
	ld hl,(0f2d4h)		;598f   ; la energia
	ld c,a			;5992
	ld b,000h		;5993
	add hl,bc			;5995
	ld de,(0f2d6h)		;5996   ; el tope, ENMAX
	or a			;599a
	sbc hl,de		;599b
	jr c,cabe_entera		;599d
	ld de,(0f2d6h)		;599f   ; se queda en el
	ld (0f2d4h),de		;59a3   ; la energia
	pop af			;59a7
	xor a			;59a8
	ret			;59a9
cabe_entera:
	pop af			;59aa
	ret			;59ab
sube_tope:		; Suma A al tope de energia
	ld hl,03afbh		;59ac   ; debajo de la energia
	exx			;59af
	ld hl,0f2d6h		;59b0   ; el tope de energia, ENMAX
	ld c,a			;59b3
	jp suma_con_signo		;59b4
pinta_nivel:
	ld hl,03adch		;59b7
	ld a,(0f2edh)		;59ba   ; el numero de nivel que se ensena, menos uno
	inc a			;59bd
	jp pinta_dos_cifras		;59be

; ----------------------------------------------------------------------
; ===== LOS ENEMIGOS =====
; ----------------------------------------------------------------------
enemigo:		; Clases 5 y 9
	bit 7,(ix+001h)		;59c1   ; en marcha?
	jp nz,enemigo_anda		;59c5
	ld (ix+016h),022h		;59c8   ; 2 x 2 letras
	ld (ix+001h),0c0h		;59cc   ; en marcha y de letras
	ld a,(ix+000h)		;59d0   ; los perseguidores ya traen su rumbo
	cp 009h		;59d3
	jr z,enemigo_prepara		;59d5
	ld (ix+008h),004h		;59d7   ; 4: quieto
enemigo_prepara:
	xor a			;59db
	ld (ix+007h),a		;59dc   ; su cuenta
	ld (ix+00bh),a		;59df   ; por que figura va
	inc a			;59e2
	ld (ix+009h),a		;59e3   ; vueltas hasta la figura siguiente
	ld a,(ix+01dh)		;59e6   ; su tipo
	add a,a			;59e9   ; dos bytes por tipo
	ld e,a			;59ea
	ld d,000h		;59eb
	ld hl,05a16h		;59ed   ; sus figuras
	add hl,de			;59f0
	ld a,(hl)			;59f1
	inc hl			;59f2
	ld h,(hl)			;59f3
	ld l,a			;59f4
	ld a,(hl)			;59f5   ; vueltas por figura y cuantas
	inc hl			;59f6
	ld b,a			;59f7
	and 00fh		;59f8   ; cuantas
	ld (ix+00ch),a		;59fa   ; cuantas figuras tiene
	srl b		;59fd   ; cada cuantas vueltas
	srl b		;59ff
	srl b		;5a01
	srl b		;5a03
	ld (ix+00ah),b		;5a05   ; vueltas por figura
	ld (ix+00eh),l		;5a08   ; sus figuras
	ld (ix+00fh),h		;5a0b   ; sus figuras, la parte alta
	call situa		;5a0e   ; donde cae
	set 2,(ix+006h)		;5a11   ; que se anime
	ret			;5a15

; ----------------------------------------------------------------------
; DATOS figuras_por_tipo: Donde estan las figuras de cada uno de los 46 tipos
;   de enemigo
;   0x5a16..0x5a72  (92 bytes)
DATA_figuras_por_tipo:
	defw 05aceh,05b03h,05ad8h,05ad8h,05addh,05addh,05addh,05ae0h	; 5a16
	defw 05ae5h,05ae9h,05aech,05aech,05aefh,05aefh,05aefh,05aefh	; 5a26
	defw 05af2h,05aefh,05aefh,05aefh,05aefh,05aefh,05aech,05aefh	; 5a36
	defw 05aefh,05aefh,05aefh,05b08h,05b08h,05b08h,05b08h,05b08h	; 5a46
	defw 05afah,05af5h,05affh,05affh,05b08h,05b08h,05b08h,05b08h	; 5a56
	defw 05b08h,05b08h,05b08h,05b08h,05b08h,05b08h	; 5a66

; ----------------------------------------------------------------------
; DATOS premio_por_tipo: Dos bytes por tipo. Primero: energia que da (media
;   cifra alta) y lo que sube el tope (baja). Segundo: puntos, en 0x573C; y si
;   el bit 4 vale 1, va disfrazado de pared hasta el primer golpe
;   0x5a72..0x5ace  (92 bytes)
DATA_premio_por_tipo:
	defb 000h,007h	; 5a72
	defb 000h,007h	; 5a74
	defb 000h,002h	; 5a76
	defb 000h,001h	; 5a78
	defb 000h,005h	; 5a7a
	defb 000h,005h	; 5a7c
	defb 000h,002h	; 5a7e
	defb 000h,004h	; 5a80
	defb 000h,004h	; 5a82
	defb 0f7h,01ah	; 5a84
	defb 000h,005h	; 5a86
	defb 000h,007h	; 5a88
	defb 000h,006h	; 5a8a
	defb 000h,007h	; 5a8c
	defb 000h,007h	; 5a8e
	defb 000h,00ah	; 5a90
	defb 000h,00ch	; 5a92
	defb 0f0h,00ah	; 5a94
	defb 000h,004h	; 5a96
	defb 0f2h,008h	; 5a98
	defb 080h,007h	; 5a9a
	defb 000h,007h	; 5a9c
	defb 021h,00ah	; 5a9e
	defb 0f1h,01ah	; 5aa0
	defb 000h,009h	; 5aa2
	defb 0f0h,00ah	; 5aa4
	defb 0f7h,01ah	; 5aa6
	defb 0f7h,01ah	; 5aa8
	defb 0f7h,01ah	; 5aaa
	defb 040h,007h	; 5aac
	defb 000h,008h	; 5aae
	defb 000h,007h	; 5ab0
	defb 000h,002h	; 5ab2
	defb 040h,007h	; 5ab4
	defb 040h,007h	; 5ab6
	defb 001h,00ah	; 5ab8
	defb 080h,00ch	; 5aba
	defb 0f8h,00fh	; 5abc
	defb 082h,00dh	; 5abe
	defb 000h,009h	; 5ac0
	defb 000h,009h	; 5ac2
	defb 000h,009h	; 5ac4
	defb 000h,000h	; 5ac6
	defb 000h,006h	; 5ac8
	defb 000h,006h	; 5aca
	defb 000h,006h	; 5acc

; ----------------------------------------------------------------------
; DATOS figuras_de_los_enemigos: Media cifra alta, vueltas por figura; baja,
;   cuantas; y detras, cada una (en letras: de cuatro en cuatro)
;   0x5ace..0x5b0a  (60 bytes)
DATA_figuras_de_los_enemigos:
	defb 010h,01ch,014h,00ch,004h,008h,000h,018h,010h,008h,034h,000h,008h,00ch,004h,032h	; 5ace  ..........4....2
	defb 000h,008h,034h,000h,008h,004h,008h,013h,000h,008h,004h,010h,000h,004h,032h,000h	; 5ade  ..4...........2.
	defb 004h,042h,000h,004h,072h,000h,004h,034h,000h,004h,008h,00ch,014h,000h,004h,008h	; 5aee  .B..r..4........
	defb 00ch,023h,000h,004h,008h,034h,000h,008h,004h,008h,010h,000h	; 5afe  .#...4......

; ======================================================================
; CODIGO 0x5b0a..0x5b8e  (132 bytes)
; ======================================================================


enemigo_anda:
	set 2,(ix+006h)		;5b0a
	call alrededor_enemigo		;5b0e   ; que tiene alrededor
	ld a,(ix+01fh)		;5b11   ; sus puntos, y si va disfrazado
	bit 4,a		;5b14   ; disfrazado de pared no se mueve
	jr z,enemigo_elige		;5b16
	ld a,004h		;5b18   ; 4: quieto
	jr enemigo_mueve		;5b1a
enemigo_elige:
	ld hl,05b8eh		;5b1c   ; su manera de moverse da la direccion
	ld a,(ix+011h)		;5b1f   ; como se mueve
	call salta_por_tabla		;5b22
enemigo_mueve:
	ld hl,05d30h		;5b25   ; y la direccion, a los movimientos
	call salta_por_tabla		;5b28
	bit 4,(ix+001h)		;5b2b   ; se ha movido?
	jr z,enemigo_sale		;5b2f
	ld hl,(0f2a1h)		;5b31   ; donde estaba
	ld a,(0f2a3h)		;5b34   ; que letra dentro del byte
	ld b,a			;5b37
	ld c,001h		;5b38   ; borra
	call marca_2x2		;5b3a   ; lo quita del plano
enemigo_sale:
	call situa		;5b3d   ; se ha salido de la pantalla?
	ret nc			;5b40
	ld l,(ix+01bh)		;5b41   ; su linea en la lista
	ld a,(ix+01ch)		;5b44   ; su linea en la lista, la parte alta
	or a			;5b47
	jr z,perseguidor_perdido		;5b48   ; los perseguidores no tienen
	ld h,a			;5b4a
	push hl			;5b4b
	call pon_en_el_plano		;5b4c   ; se queda marcado en el plano donde estaba
	pop hl			;5b4f
	ld a,(ix+014h)		;5b50   ; su fila
	ld c,(ix+01fh)		;5b53   ; sus puntos, y si va disfrazado
	bit 4,c		;5b56   ; el disfraz ya no
	jr nz,devuelve_duro		;5b58
	set 7,a		;5b5a   ; bit 7: no volver a disfrazarlo
devuelve_duro:
	bit 5,c		;5b5c
	jr z,devuelve		;5b5e
	set 6,a		;5b60   ; bit 6: de los de 99 golpes
devuelve:
	ld (hl),a			;5b62   ; fila
	inc hl			;5b63
	ld a,(ix+012h)		;5b64   ; su columna
	ld (hl),a			;5b67   ; columna
	inc hl			;5b68
	ld a,(ix+013h)		;5b69   ; su columna, el bit 8
	ld b,(ix+01dh)		;5b6c   ; su tipo
	sla b		;5b6f   ; el tipo, y el bit 8 de la columna
	or b			;5b71
	ld (hl),a			;5b72
	inc hl			;5b73
	ld a,(hl)			;5b74
	and 0f0h		;5b75   ; como se mueve
	ld b,(ix+019h)		;5b77   ; los golpes que aguanta
	or b			;5b7a   ; con los golpes que le queden
	ld (hl),a			;5b7b
	bit 5,c		;5b7c
	jr z,libera_ficha		;5b7e
	ld (hl),b			;5b80   ; en estos, el byte entero
libera_ficha:
	xor a			;5b81   ; la ficha, libre
	ld (ix+000h),a		;5b82   ; su clase
	ld (ix+001h),a		;5b85   ; sus marcas
	ret			;5b88
perseguidor_perdido:
	call borra_del_plano		;5b89   ; fuera del plano, y no vuelve
	jr libera_ficha		;5b8c

; ----------------------------------------------------------------------
; DATOS maneras_de_moverse: Nueve: quieto, diagonal hacia Thexder, cayendo,
;   hacia el centro, volando, dos veces andando con caida, al azar y otra vez
;   hacia el centro
;   0x5b8e..0x5ba0  (18 bytes)
DATA_maneras_de_moverse:
	defw 05ba0h,05ba3h,05be7h,05beah,05c21h,05cf1h,05cf1h,05d0fh,05beah	; 5b8e

; ======================================================================
; CODIGO 0x5ba0..0x5c4c  (172 bytes)
; ======================================================================


anda_quieto:		; Manera 0: no se mueve
	ld a,004h		;5ba0
	ret			;5ba2
anda_de_lado_y_mira:		; Manera 1: cada siete vueltas elige una diagonal hacia Thexder
	inc (ix+007h)		;5ba3   ; su cuenta
	ld a,(ix+007h)		;5ba6
	cp 007h		;5ba9
	jr c,anda_como_iba		;5bab
	bit 5,(ix+001h)		;5bad   ; solo si se ve
	jr z,anda_como_iba		;5bb1
	ld (ix+007h),000h		;5bb3   ; su cuenta
	ld a,(0e314h)		;5bb7   ; Thexder esta por encima?
	cp (ix+014h)		;5bba   ; su fila
	jr c,sube_hacia_el		;5bbd
	call esta_a_su_izquierda		;5bbf
	ld a,006h		;5bc2   ; 6: abajo a la derecha
	jr c,anda_apunta		;5bc4
	ld a,000h		;5bc6   ; 0: abajo a la izquierda
	jr anda_apunta		;5bc8
sube_hacia_el:
	call esta_a_su_izquierda		;5bca
	ld a,008h		;5bcd   ; 8: arriba a la derecha
	jr c,anda_apunta		;5bcf
	ld a,002h		;5bd1   ; 2: arriba a la izquierda
anda_apunta:
	ld (ix+008h),a		;5bd3   ; su rumbo
	ret			;5bd6
anda_como_iba:
	ld a,(ix+008h)		;5bd7   ; su rumbo
	ret			;5bda
esta_a_su_izquierda:		; Acarreo si esta a la izquierda de Thexder
	call su_columna		;5bdb   ; la columna de la ficha
	ld de,(0e312h)		;5bde   ; la columna de Thexder
	inc de			;5be2
	or a			;5be3
	sbc hl,de		;5be4
	ret			;5be6
anda_cayendo:		; Manera 2: cae
	ld a,003h		;5be7   ; 3: abajo
	ret			;5be9
anda_hacia_el_centro:		; Maneras 3 y 8: de lado, a la mitad de velocidad
	ld a,(0f2cah)		;5bea   ; la cuenta de vueltas del juego
	and 001h		;5bed   ; una vuelta si y otra no
	ld a,004h		;5bef
	ret z			;5bf1
	ld a,(ix+01dh)		;5bf2   ; su tipo
	cp 01fh		;5bf5   ; el tipo 1F tiene que estar en la pantalla
	jr nz,anda_centro_justo		;5bf7
	bit 5,(ix+001h)		;5bf9   ; sus marcas
	jr z,anda_quieto		;5bfd
	ld a,(ix+003h)		;5bff   ; su X
	cp 00eh		;5c02   ; a la izquierda de Thexder, que siempre esta en el centro
	jr c,anda_a_la_derecha		;5c04
	cp 012h		;5c06   ; encima de el: se queda
	jr nc,anda_a_la_izquierda		;5c08
	ret			;5c0a
anda_a_la_derecha:
	ld a,007h		;5c0b
	jr anda_de_lado		;5c0d
anda_a_la_izquierda:
	ld a,001h		;5c0f
anda_de_lado:
	ld (ix+008h),a		;5c11   ; su rumbo
	ret			;5c14
anda_centro_justo:
	ld a,(ix+003h)		;5c15   ; su X
	cp 00fh		;5c18
	jr c,anda_a_la_derecha		;5c1a
	cp 011h		;5c1c
	jr nc,anda_a_la_izquierda		;5c1e
	ret			;5c20
anda_volando:		; Manera 4: ocho direcciones, buscando a Thexder y rodeando paredes
	call elige_rumbo		;5c21
	ld (ix+008h),a		;5c24   ; su rumbo
	ex af,af'			;5c27
	ld a,(ix+01dh)		;5c28   ; el tipo 0 tiene un dibujo para cada direccion
	or a			;5c2b
	jr nz,anda_volando_otros		;5c2c
	set 6,(ix+006h)		;5c2e   ; lo pone aqui y no la animacion
	ex af,af'			;5c32
	push af			;5c33
	ld hl,05c55h		;5c34
	ld e,a			;5c37
	ld d,000h		;5c38
	add hl,de			;5c3a
	ld a,(hl)			;5c3b
	ld (ix+004h),a		;5c3c   ; su dibujo
	pop af			;5c3f
	jr anda_volando_direccion		;5c40
anda_volando_otros:
	ex af,af'			;5c42
anda_volando_direccion:
	ld hl,05c4ch		;5c43   ; del rumbo a la direccion del mando
	ld e,a			;5c46
	ld d,000h		;5c47
	add hl,de			;5c49
	ld a,(hl)			;5c4a
	ret			;5c4b

; ----------------------------------------------------------------------
; DATOS direccion_por_rumbo: Del rumbo (0 derecha, contra el reloj) a la
;   direccion del mando. 8: ninguna
;   0x5c4c..0x5c55  (9 bytes)
DATA_direccion_por_rumbo:
	defb 007h,008h,005h,002h,001h,000h,003h,006h,004h	; 5c4c  .........

; ----------------------------------------------------------------------
; DATOS dibujo_por_rumbo: Los del tipo 0, desde la letra 10
;   0x5c55..0x5c5e  (9 bytes)
DATA_dibujo_por_rumbo:
	defb 020h,018h,010h,01ch,024h,02ch,014h,028h,020h	; 5c55   ...$,.( 

; ======================================================================
; CODIGO 0x5c5e..0x5c9c  (62 bytes)
; ======================================================================


elige_rumbo:
	ld a,(0f2c5h)		;5c5e   ; que lados hay libres
	or a			;5c61
	jr nz,rumbo_a_thexder		;5c62   ; algo tiene alrededor
rumbo_gira_uno:
	ld a,(ix+008h)		;5c64   ; encerrado: gira un octavo
	dec a			;5c67
	and 007h		;5c68
	ret			;5c6a
rumbo_a_thexder:
	call rumbo_hacia		;5c6b   ; donde esta Thexder
	cp 008h		;5c6e
	jr z,rumbo_gira_uno		;5c70   ; en el mismo sitio
	ld e,(ix+008h)		;5c72   ; su rumbo
	ld d,000h		;5c75
	cp e			;5c77
	jr nz,rumbo_busca		;5c78   ; no es el que llevaba
	call rumbo_libre		;5c7a   ; esta libre por ahi?
	ld a,e			;5c7d
	ret z			;5c7e   ; si: sigue
rumbo_busca:
	ld a,e			;5c7f
	ld b,008h		;5c80   ; los ocho, uno detras de otro
rumbo_prueba:
	dec a			;5c82
	and 007h		;5c83
	ld e,a			;5c85
	call rumbo_libre		;5c86   ; cabe por ahi?
	ld a,e			;5c89
	ret z			;5c8a   ; libre
	dec b			;5c8b
	jp nz,rumbo_prueba		;5c8c
	jp rumbo_gira_uno		;5c8f   ; ninguno
rumbo_libre:		; Cero si esta libre el lado al que lleva el rumbo E
	ld hl,05c9ch		;5c92
	add hl,de			;5c95
	ld a,(0f2c5h)		;5c96   ; que lados hay libres
	cpl			;5c99   ; un 1 es libre: al reves
	and (hl)			;5c9a
	ret			;5c9b

; ----------------------------------------------------------------------
; DATOS lados_por_rumbo: Que bits de "alrededor" tienen que estar libres para
;   ir en cada rumbo
;   0x5c9c..0x5ca4  (8 bytes)
DATA_lados_por_rumbo:
	defb 002h,046h,004h,015h,001h,029h,008h,08ah	; 5c9c  .F...)..

; ======================================================================
; CODIGO 0x5ca4..0x5ce5  (65 bytes)
; ======================================================================


rumbo_hacia:		; El rumbo que lleva a Thexder; 8, si esta encima
	ld c,000h		;5ca4
	ld a,(0e303h)		;5ca6   ; la X de Thexder
	inc a			;5ca9
	sub (ix+003h)		;5caa   ; columnas de diferencia
	jr nc,hacia_filas		;5cad
	neg		;5caf
	set 0,c		;5cb1   ; Thexder, a la izquierda
hacia_filas:
	ld l,a			;5cb3
	add a,a			;5cb4   ; el doble
	ld e,a			;5cb5
	ld a,(0e314h)		;5cb6   ; la fila de Thexder
	inc a			;5cb9
	sub (ix+014h)		;5cba   ; filas de diferencia
	jr nc,hacia_junta		;5cbd
	neg		;5cbf
	set 1,c		;5cc1   ; Thexder, por encima
hacia_junta:
	ld h,a			;5cc3
	add a,a			;5cc4
	ld d,a			;5cc5
	or l			;5cc6   ; ninguna de las dos
	ld a,008h		;5cc7
	ret z			;5cc9
	ld b,000h		;5cca
	ld a,d			;5ccc
	sub l			;5ccd   ; mucho mas de lado que de alto?
	jr c,hacia_tabla		;5cce
	ld b,002h		;5cd0   ; mucho mas de alto?
	ld a,e			;5cd2
	sub h			;5cd3
	jr c,hacia_tabla		;5cd4
	ld b,001h		;5cd6   ; parecidas: en diagonal
hacia_tabla:
	ld a,c			;5cd8
	add a,a			;5cd9   ; tres entradas por cada lado
	add a,c			;5cda
	add a,b			;5cdb
	ld hl,05ce5h		;5cdc
	ld e,a			;5cdf
	ld d,000h		;5ce0
	add hl,de			;5ce2
	ld a,(hl)			;5ce3
	ret			;5ce4

; ----------------------------------------------------------------------
; DATOS rumbos_hacia: Tres por cuadrante: de lado, en diagonal y de alto
;   0x5ce5..0x5cf1  (12 bytes)
DATA_rumbos_hacia:
	defb 000h,007h,006h	; 5ce5
	defb 004h,005h,006h	; 5ce8
	defb 000h,001h,002h	; 5ceb
	defb 004h,003h,002h	; 5cee

; ======================================================================
; CODIGO 0x5cf1..0x5d30  (63 bytes)
; ======================================================================


anda_y_cae:		; Maneras 5 y 6: anda hacia Thexder y cae si no hay suelo
	ld a,(0f2cah)		;5cf1   ; la cuenta de vueltas del juego
	and 001h		;5cf4   ; una vuelta si y otra no
	ld a,004h		;5cf6
	ret z			;5cf8
	ld a,(0f2c5h)		;5cf9   ; que lados hay libres
	bit 3,a		;5cfc   ; sin suelo?
	jp nz,anda_cayendo		;5cfe
	ld a,(ix+003h)		;5d01   ; su X
	cp 00fh		;5d04   ; Thexder, a la derecha
	jp c,anda_a_la_derecha		;5d06
	cp 011h		;5d09   ; a la izquierda
	jp nc,anda_a_la_izquierda		;5d0b
	ret			;5d0e
anda_al_azar:		; Manera 7: cae, y en el suelo va a un lado o a otro
	ld a,(0f2c5h)		;5d0f   ; que lados hay libres
	bit 3,a		;5d12
	jp nz,anda_cayendo		;5d14
	inc (ix+007h)		;5d17   ; su cuenta
	ld a,(ix+007h)		;5d1a
	cp 003h		;5d1d   ; elige cada tres vueltas
	jp c,anda_como_iba		;5d1f
	ld (ix+007h),000h		;5d22   ; su cuenta
	ld a,r		;5d26   ; al azar
	bit 0,a		;5d28
	jp z,anda_a_la_derecha		;5d2a
	jp anda_a_la_izquierda		;5d2d

; ----------------------------------------------------------------------
; DATOS movimientos_del_enemigo: Una rutina por direccion, en el orden del
;   mando
;   0x5d30..0x5d42  (18 bytes)
DATA_movimientos_del_enemigo:
	defw 05d42h,05d50h,05d53h,05d61h,05d64h,05d65h,05d68h,05d76h,05d79h	; 5d30

; ======================================================================
; CODIGO 0x5d42..0x5da8  (102 bytes)
; ======================================================================


mueve_abajo_izquierda:
	ld a,(0f2c5h)		;5d42   ; que lados hay libres
	and 029h		;5d45   ; las tres libres, o no se mueve
	cp 029h		;5d47
	ret nz			;5d49
	call mueve_izquierda		;5d4a   ; a la izquierda
	jp baja_mira		;5d4d
mueve_a_izquierda:
	jp mueve_izquierda		;5d50   ; a la izquierda
mueve_arriba_izquierda:
	ld a,(0f2c5h)		;5d53   ; que lados hay libres
	and 015h		;5d56
	cp 015h		;5d58
	ret nz			;5d5a
	call mueve_izquierda		;5d5b   ; a la izquierda
	jp sube_2		;5d5e
mueve_abajo:
	jp baja_mira		;5d61
mueve_nada:
	ret			;5d64
mueve_arriba:
	jp sube_2		;5d65
mueve_abajo_derecha:
	ld a,(0f2c5h)		;5d68   ; que lados hay libres
	and 08ah		;5d6b
	cp 08ah		;5d6d
	ret nz			;5d6f
	call mueve_derecha		;5d70   ; a la derecha
	jp baja_mira		;5d73
mueve_a_derecha:
	jp mueve_derecha		;5d76   ; a la derecha
mueve_arriba_derecha:
	ld a,(0f2c5h)		;5d79   ; que lados hay libres
	and 046h		;5d7c
	cp 046h		;5d7e
	ret nz			;5d80
	call mueve_derecha		;5d81   ; a la derecha
	jp sube_2		;5d84
pon_columna:
	ld (ix+012h),l		;5d87   ; su columna
	ld (ix+013h),h		;5d8a   ; su columna, el bit 8
	ret			;5d8d
su_columna:
	ld l,(ix+012h)		;5d8e   ; su columna
	ld h,(ix+013h)		;5d91   ; su columna, el bit 8
	ret			;5d94
estallido:		; Clase 8: cinco dibujos y se acaba
	bit 7,(ix+001h)		;5d95   ; sus marcas
	ret z			;5d99
	set 2,(ix+006h)		;5d9a
	ld a,(ix+00bh)		;5d9e   ; ha dado la vuelta?
	or a			;5da1
	ret nz			;5da2
	res 7,(ix+001h)		;5da3   ; fuera
	ret			;5da7

; ----------------------------------------------------------------------
; DATOS figuras_del_estallido
;   0x5da8..0x5dad  (5 bytes)
DATA_figuras_del_estallido:
	defb 080h,080h,084h,088h,08ch	; 5da8

; ======================================================================
; CODIGO 0x5dad..0x5f7d  (464 bytes)
; ======================================================================


alrededor_enemigo:		; Lo mismo que alrededor, pero para 2 x 2 letras y mirando el plano, no la pantalla
	call busca_en_el_plano		;5dad   ; donde esta en el plano
	ld de,0ff88h		;5db0   ; la fila de encima
	add hl,de			;5db3
	ld c,000h		;5db4
	call cuatro_letras		;5db6   ; una fila del plano
	ld a,0c0h		;5db9   ; la esquina de la izquierda
	and d			;5dbb
	jr nz,mira_encima		;5dbc
	set 4,c		;5dbe   ; libre
mira_encima:
	ld a,03ch		;5dc0
	and d			;5dc2
	jr nz,mira_esquina_derecha		;5dc3
	set 2,c		;5dc5
mira_esquina_derecha:
	ld a,003h		;5dc7
	and d			;5dc9
	jr nz,mira_lados		;5dca
	set 6,c		;5dcc
mira_lados:
	call cuatro_letras		;5dce   ; las dos filas del enemigo
	ld a,d			;5dd1
	ex af,af'			;5dd2
	call cuatro_letras		;5dd3   ; una fila del plano
	ex af,af'			;5dd6
	or d			;5dd7
	ld d,a			;5dd8
	ld a,0c0h		;5dd9   ; la columna de la izquierda
	and d			;5ddb
	jr nz,mira_lado_derecho		;5ddc
	set 0,c		;5dde
mira_lado_derecho:
	ld a,003h		;5de0
	and d			;5de2
	jr nz,mira_debajo		;5de3
	set 1,c		;5de5
mira_debajo:
	call cuatro_letras		;5de7   ; la fila de debajo
	ld a,0c0h		;5dea
	and d			;5dec
	jr nz,mira_suelo		;5ded
	set 5,c		;5def
mira_suelo:
	ld a,03ch		;5df1
	and d			;5df3
	jr nz,mira_esquina_final		;5df4
	set 3,c		;5df6
mira_esquina_final:
	ld a,003h		;5df8
	and d			;5dfa
	jr nz,alrededor_enemigo_guarda		;5dfb
	set 7,c		;5dfd
alrededor_enemigo_guarda:
	ld a,c			;5dff
	ld (0f2c5h),a		;5e00   ; que lados hay libres
	ret			;5e03
cuatro_letras:		; En D, cuatro letras seguidas del plano: la de la izquierda del enemigo, sus dos y la de la derecha
	ld a,(0f2a3h)		;5e04   ; en que letra del byte cae
	or a			;5e07
	jr nz,cuatro_letras_corre		;5e08   ; no es la primera
	dec hl			;5e0a   ; empieza en el byte anterior
	ld d,(hl)			;5e0b
	inc hl			;5e0c
	ld e,(hl)			;5e0d
	inc hl			;5e0e
	srl d		;5e0f   ; las corre dos bits por letra
	rr e		;5e11
	srl d		;5e13
	rr e		;5e15
	ld d,e			;5e17
	jr cuatro_letras_baja		;5e18
cuatro_letras_corre:
	ld d,(hl)			;5e1a
	inc hl			;5e1b
	ld e,(hl)			;5e1c
	dec a			;5e1d
	jr z,cuatro_letras_baja		;5e1e   ; la segunda: ya estan en su sitio
	add a,a			;5e20
	ld b,a			;5e21
cuatro_letras_bit:
	sla e		;5e22
	rl d		;5e24
	djnz cuatro_letras_bit		;5e26
cuatro_letras_baja:
	ld a,c			;5e28
	ld bc,00077h		;5e29   ; la fila siguiente
	add hl,bc			;5e2c
	ld c,a			;5e2d
	ret			;5e2e

; ----------------------------------------------------------------------
; ===== FIN DE NIVEL =====
; ----------------------------------------------------------------------
mira_final:
	ld a,(0e314h)		;5e2f   ; la fila de Thexder
	sub 021h		;5e32   ; fila 33?
	ret nz			;5e34
	ld de,(0e312h)		;5e35   ; la columna de Thexder
	ld a,(0f2d8h)		;5e39   ; el nivel, de 0 a 9
	cp 009h		;5e3c   ; el ultimo nivel?
	jr nz,final_normal		;5e3e
	ld hl,0004ah		;5e40   ; su salida, en la columna 74
	jr final_columna		;5e43
final_normal:
	ld hl,001ceh		;5e45   ; la de los otros nueve, en la 462
final_columna:
	or a			;5e48
	sbc hl,de		;5e49
	ret nz			;5e4b
	ld a,(0f2b4h)		;5e4c   ; de avion y mirando a la derecha
	or a			;5e4f
	ret nz			;5e50   ; si no, no cuenta
	call borra_fichas		;5e51   ; fuera los enemigos
	ld a,008h		;5e54   ; clase 8
	ld (0e880h),a		;5e56   ; el segundo estallido
	ld ix,0e300h		;5e59   ; la ficha de Thexder: su clase
	call situa		;5e5d   ; donde cae en la pantalla
	ld hl,0ec40h		;5e60   ; la fila 10 de la zona de juego y las dos que siguen, en blanco
	ld de,0ec41h		;5e63   ; las filas del letrero, un byte mas alla
	ld bc,0006ah		;5e66
	ld (hl),000h		;5e69
	ldir		;5e6b
	call pinta_objetos		;5e6d   ; Thexder encima
	ld a,0ffh		;5e70   ; el escudo, fuera
	ld (0eed0h),a		;5e72   ; los sprites del escudo
	call para_fichas		;5e75
	ld hl,05f7dh		;5e78   ; LEVEL nn COMPLETED
	ld de,0ce58h		;5e7b   ; el plano del nivel, o un sitio de paso
	ld bc,00012h		;5e7e
	ldir		;5e81
	ld a,003h		;5e83   ; un 3 detras del ultimo: una letra de pared
	ld (de),a			;5e85
	ld hl,0ce5eh		;5e86   ; el numero dentro del letrero
	ld b,030h		;5e89   ; la cifra 0
	ld a,(0f2edh)		;5e8b   ; el numero de nivel que se ensena
	inc a			;5e8e
letrero_decenas:
	cp 00ah		;5e8f
	jr c,letrero_unidades		;5e91
	sub 00ah		;5e93
	inc b			;5e95
	jr letrero_decenas		;5e96
letrero_unidades:
	ld (hl),b			;5e98
	inc hl			;5e99
	add a,030h		;5e9a
	ld (hl),a			;5e9c
	ld b,031h		;5e9d   ; 49 pasos
	ld de,0ebaeh		;5e9f   ; a la derecha de la zona de juego
	xor a			;5ea2
	ld (0f29ah),a		;5ea3   ; interrupciones que van en esta vuelta: a cero
letrero_paso:		; El letrero entra por la derecha y sale por la izquierda
	push bc			;5ea6
	ld hl,0ce58h		;5ea7   ; el plano del nivel, o un sitio de paso
	ld bc,00013h		;5eaa
	push de			;5ead   ; 18 letras y la de detras
	ldir		;5eae
	ld hl,0ead8h		;5eb0   ; borra lo que se ha salido
	ld de,0ebb0h		;5eb3   ; la fila de encima del letrero
	ld bc,00024h		;5eb6
	ldir		;5eb9
	ld hl,0ead8h		;5ebb   ; la zona de juego: 21 filas de 36 letras
	ld de,0eb68h		;5ebe   ; la fila de debajo del letrero
	ld bc,00024h		;5ec1
	ldir		;5ec4
	call pinta_zona		;5ec6   ; a la pantalla
letrero_espera:
	ld hl,0f29ah		;5ec9   ; interrupciones que van en esta vuelta
	ld a,(hl)			;5ecc
	cp 004h		;5ecd   ; cuatro cuadros por letra
	jr c,letrero_espera		;5ecf
	ld (hl),000h		;5ed1
	pop de			;5ed3
	dec de			;5ed4   ; una letra a la izquierda
	pop bc			;5ed5
	ld a,01ah		;5ed6   ; en medio de la pantalla
	cp b			;5ed8
	jr nz,letrero_otro		;5ed9
	exx			;5edb
	ld e,00ah		;5edc   ; se para un momento
	call espera		;5ede   ; un momento
	exx			;5ee1
letrero_otro:
	djnz letrero_paso		;5ee2
	ld a,(0f2eah)		;5ee4   ; ha usado el escudo en este nivel?
	or a			;5ee7
	jr nz,premio_corto		;5ee8
	ld a,01eh		;5eea   ; no: 30 mas de tope
	call sube_tope		;5eec   ; y al tope
	ld a,064h		;5eef   ; y 100 de energia
	call cambia_energia		;5ef1   ; a la barra
	ld a,010h		;5ef4   ; y 100.000 puntos
	call suma_puntos		;5ef6   ; al marcador
	jr nivel_siguiente		;5ef9
premio_corto:
	ld a,00ah		;5efb   ; si: solo 10 mas de tope
	call sube_tope		;5efd   ; y al tope
nivel_siguiente:
	ld a,001h		;5f00
	ld hl,00000h		;5f02
	ld (0f2b3h),a		;5f05   ; fila de arriba de la pantalla
	ld (0f2b1h),hl		;5f08   ; columna de la izquierda de la pantalla
	ld hl,0000fh		;5f0b   ; columna 15, fila 11
	ld a,00bh		;5f0e
	ld (0e312h),hl		;5f10   ; la columna de Thexder
	ld (0e314h),a		;5f13   ; la fila de Thexder
	ld a,(0f2edh)		;5f16   ; el numero que se ensena no vuelve a empezar
	inc a			;5f19
	ld (0f2edh),a		;5f1a   ; el numero de nivel que se ensena, menos uno
	ld a,(0f2d8h)		;5f1d   ; el nivel de verdad
	inc a			;5f20
	cp 00ah		;5f21   ; eran los diez?
	jr c,nivel_nuevo		;5f23
	ld hl,0f281h		;5f25   ; las marcas de la partida: bit 1, se acabo; bit 6, los diez niveles; bit 7, boton suelto
	set 6,(hl)		;5f28   ; bit 6: hay que dar la enhorabuena
	ld hl,(0f2eeh)		;5f2a   ; cada vuelta completa quita 128 al tiempo
	ld a,004h		;5f2d   ; hasta 1280
	cp h			;5f2f
	jr c,vuelta_al_segundo		;5f30
	ld de,00080h		;5f32
	add hl,de			;5f35
	ld (0f2eeh),hl		;5f36   ; lo que se descuenta del tiempo, 128 por vuelta completa
vuelta_al_segundo:
	ld a,001h		;5f39   ; y sigue por el nivel 2: el 1 no se repite
nivel_nuevo:
	ld (0f2d8h),a		;5f3b   ; el nivel, de 0 a 9
	call carga_nivel		;5f3e   ; el nivel siguiente
	ld a,007h		;5f41   ; entra de avion
	ld (0e300h),a		;5f43   ; la ficha de Thexder: su clase
	call despliega		;5f46   ; el plano, desplegado
	ld hl,0f2cah		;5f49   ; la cuenta de vueltas del juego
	inc (hl)			;5f4c
	call despliega		;5f4d   ; el plano, desplegado
	ld hl,0f2cah		;5f50   ; la cuenta de vueltas del juego
	inc (hl)			;5f53
	ld hl,0f281h		;5f54   ; han sido los diez?
	bit 6,(hl)		;5f57
	jr z,nivel_nuevo_numero		;5f59
	res 6,(hl)		;5f5b
	ld a,(0f2e9h)		;5f5d   ; si se ha usado el truco
	bit 0,a		;5f60   ; con el truco no hay enhorabuena
	ret nz			;5f62
	ld hl,03800h		;5f63   ; las siete primeras filas
	ld bc,000e0h		;5f66
	xor a			;5f69
	call llena_vram		;5f6a   ; todas iguales
	ld b,003h		;5f6d   ; tres textos
	ld hl,05f8fh		;5f6f
	call pinta_textos		;5f72   ; los textos
espera_disparo:
	call mira_disparo		;5f75   ; PUSH TRIGGER
	jr z,espera_disparo		;5f78
nivel_nuevo_numero:
	jp pinta_nivel		;5f7a

; ----------------------------------------------------------------------
; DATOS texto_nivel_completado: "LEVEL 00 COMPLETED". Los dos ceros se cambian
;   en la RAM
;   0x5f7d..0x5f8f  (18 bytes)
DATA_texto_nivel_completado:
	defb 04ch,045h,056h,045h,04ch,000h,030h,030h,000h,043h,04fh,04dh,050h,04ch,045h,054h,045h,044h	; 5f7d  LEVEL.00.COMPLETED

; ----------------------------------------------------------------------
; DATOS textos_de_enhorabuena: Tres direcciones y tres textos: cuantas letras,
;   sitio en la VRAM y las letras
;   0x5f8f..0x5fdf  (80 bytes)
DATA_textos_de_enhorabuena:
	defb 095h,05fh,0a7h,05fh,0bfh,05fh,00fh,029h,038h,043h,04fh,04eh,047h,052h,041h,054h	; 5f8f  ._._._.)8CONGRAT
	defb 055h,04ch,041h,054h,049h,04fh,04eh,053h,015h,066h,038h,043h,04fh,04dh,050h,04ch	; 5f9f  ULATIONS.f8COMPL
	defb 045h,054h,045h,044h,000h,041h,04ch,04ch,000h,04dh,049h,053h,053h,049h,04fh,04eh	; 5faf  ETED.ALL.MISSION
	defb 01dh,0a2h,038h,050h,055h,053h,048h,000h,054h,052h,049h,047h,047h,045h,052h,000h	; 5fbf  ..8PUSH.TRIGGER.
	defb 046h,04fh,052h,000h,04eh,045h,058h,054h,000h,04dh,049h,053h,053h,049h,04fh,04eh	; 5fcf  FOR.NEXT.MISSION

; ======================================================================
; CODIGO 0x5fdf..0x60a3  (196 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== MUERTE Y GAME OVER =====
; ----------------------------------------------------------------------
muere:
	ld a,0ffh		;5fdf
	ld (0eed0h),a		;5fe1   ; los sprites del escudo
	ld a,080h		;5fe4   ; bit 7: la interrupcion deja en paz su figura
	ld (0f2d0h),a		;5fe6   ; que tercios hay que refrescar; bit 7, esta explotando
	ld ix,0e300h		;5fe9   ; la ficha de Thexder: su clase
	ld a,(0f2b3h)		;5fed   ; fila de arriba de la pantalla
	ld b,a			;5ff0
	ld a,(0e314h)		;5ff1   ; donde esta, en puntos
	sub b			;5ff4
	add a,a			;5ff5
	add a,a			;5ff6
	add a,a			;5ff7
	sub 008h		;5ff8   ; un poco mas arriba
	ld (0f2dch),a		;5ffa   ; la Y de la explosion
	xor a			;5ffd
	ld iy,0e900h		;5ffe   ; el laser, fuera
	ld (ix+000h),a		;6002   ; su clase
	ld (iy+001h),a		;6005   ; sus marcas
	ld (iy+002h),0e0h		;6008   ; su Y
	call calla_voces		;600c   ; calla
	ld b,048h		;600f   ; 72 estallidos
muere_estallido:
	push bc			;6011
	ld a,r		;6012   ; al azar, por encima de el
	and 01fh		;6014
	ld b,a			;6016
	ld a,(0f2dch)		;6017   ; la Y de la explosion
	add a,b			;601a
	ld (ix+002h),a		;601b   ; su Y
	ld a,r		;601e
	and 00fh		;6020
	add a,074h		;6022   ; columnas 14 a 16
	ld (ix+003h),a		;6024   ; su X
	call pon_estallido		;6027   ; un estallido
	call mueve_fichas		;602a   ; que se muevan
	pop bc			;602d
	bit 1,b		;602e   ; dos si y dos no
	jr z,muere_otro		;6030
	ld a,004h		;6032   ; sonido 4
	call suena		;6034   ; que suene
muere_otro:
	djnz muere_estallido		;6037
	ld a,(0e316h)		;6039   ; su tamano
	cp 043h		;603c
	jr z,muere_robot		;603e   ; el robot
	ld de,0ce40h		;6040   ; los restos ocupan cuatro filas: el avion se salta la primera
	jr pinta_restos		;6043
muere_robot:
	ld de,0ce58h		;6045   ; el plano del nivel, o un sitio de paso
pinta_restos:
	ld hl,060ach		;6048   ; el dibujo de los restos
	call suelta		;604b   ; sin comprimir
	ld a,060h		;604e
	ld (0f2c6h),a		;6050   ; bytes de la figura: 72 o 96
	ld a,01ch		;6053   ; figura 1C
	ld (0f2b4h),a		;6055   ; la figura de Thexder
	ld hl,0f2d0h		;6058   ; que tercios hay que refrescar; bit 7, esta explotando
	res 7,(hl)		;605b   ; que la interrupcion copie la figura
	call marca_tercios		;605d
	ld hl,0f29ah		;6060   ; interrupciones que van en esta vuelta
	ld (hl),000h		;6063
muere_espera:
	ld a,(hl)			;6065   ; que haya pasado
	or a			;6066
	jr z,muere_espera		;6067
	call para_fichas		;6069   ; fuera estallidos y laser
	ld e,010h		;606c
	call espera		;606e   ; un momento
	ld hl,060a3h		;6071   ; GAME OVER
	ld de,0390ch		;6074   ; en medio de la pantalla
	ld bc,00009h		;6077
	call ram_a_vram		;607a   ; a la VRAM
	xor a			;607d
	ld (0ef59h),a		;607e   ; aviso de que la melodia ha acabado: a cero
	ld a,005h		;6081   ; sonido 5: la melodia de GAME OVER
	call suena		;6083   ; que suene
fin_espera:
	call mira_disparo		;6086   ; un boton
	jr nz,fin_portada		;6089
	ld a,(0ef59h)		;608b   ; la melodia avisa de que ha acabado
	or a			;608e
	jr z,fin_espera		;608f
	ld e,005h		;6091
	call espera		;6093   ; un momento
fin_portada:
	call calla_voces		;6096   ; silencio
	call borra_zona		;6099
	xor a			;609c
	ld (0f281h),a		;609d   ; las marcas de la partida: bit 1, se acabo; bit 6, los diez niveles; bit 7, boton suelto: a cero
	jp partida_nueva		;60a0   ; otra partida

; ----------------------------------------------------------------------
; DATOS texto_game_over
;   0x60a3..0x60ac  (9 bytes)
DATA_texto_game_over:
	defb 047h,041h,04dh,045h,000h,04fh,056h,045h,052h	; 60a3  GAME.OVER

; ----------------------------------------------------------------------
; DATOS restos_de_thexder: Comprimido: 96 bytes de dibujo y 96 de color. La
;   figura 1C
;   0x60ac..0x6105  (89 bytes)
DATA_restos_de_thexder:
	defb 0ffh,000h,024h,008h,018h,030h,06eh,0ffh,000h,010h,082h,030h,05ch,003h,018h,059h	; 60ac  ..$..0n....0\..Y
	defb 053h,00bh,0ffh,000h,005h,0ffh,060h,003h,000h,010h,008h,007h,006h,012h,012h,003h	; 60bc  S.....`.........
	defb 000h,067h,08bh,000h,061h,0cch,0fah,0fdh,000h,010h,048h,0e2h,007h,044h,01bh,0f0h	; 60cc  .g..a.....H..D..
	defb 0ffh,000h,024h,0ffh,0e0h,004h,0ffh,000h,010h,0ffh,0e0h,007h,070h,0ffh,000h,005h	; 60dc  ..$.........p...
	defb 0ffh,080h,003h,000h,050h,050h,070h,0ffh,0e0h,004h,000h,050h,050h,000h,0ffh,0e0h	; 60ec  ....PPp....PP...
	defb 004h,000h,0ffh,0e0h,005h,080h,008h,0ffh,0ffh	; 60fc  .........

; ======================================================================
; CODIGO 0x6105..0x62d7  (466 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL LASER =====
; ----------------------------------------------------------------------
apunta:		; El robot dispara solo al enemigo que toque, alternando entre todos los que hay a ese lado
	ld a,(0e300h)		;6105   ; el avion dispara recto
	dec a			;6108
	ret nz			;6109
	ld iy,(0f2c2h)		;610a   ; por el que se quedo la vez anterior
	ld b,03fh		;610e   ; da la vuelta entera a las fichas
apunta_mira:
	ld a,(iy+000h)		;6110   ; su clase
	or a			;6113
	jr z,apunta_otra		;6114   ; libre
	cp 008h		;6116   ; ya no quedan enemigos: vuelve al principio
	jr nz,apunta_a_este		;6118
	ld iy,0e300h		;611a   ; la ficha de Thexder: su clase
apunta_otra:
	ld de,00020h		;611e
	add iy,de		;6121
	djnz apunta_mira		;6123
	ld (0f2c2h),iy		;6125   ; no hay ninguno
	bit 1,(ix+001h)		;6129   ; dispara de frente
	jr z,apunta_derecha		;612d
	ld a,0f0h		;612f   ; -16: hacia la izquierda
	ld bc,08c84h		;6131   ; las dos bocas, a la izquierda
	jr apunta_de_frente		;6134
apunta_derecha:
	ld a,010h		;6136   ; 16 puntos a la derecha
	ld bc,0848ch		;6138
apunta_de_frente:
	ld hl,00000h		;613b   ; sin desviarse
	ld (0f2b9h),hl		;613e   ; la pendiente del laser
	ld (0f2b8h),a		;6141   ; lo que avanza el laser hacia el otro lado
	xor a			;6144
	ld (0f2c1h),a		;6145   ; hacia donde sale: 1 a la derecha, 2 arriba, 4 mas de alto que de lado: a cero
	ld (0f2beh),a		;6148   ; el dibujo del laser
	ld (0f2b7h),a		;614b   ; lo que avanza el laser en Y, o lo que le sobra
	ld a,b			;614e
	ld (0f2cbh),a		;614f   ; primer punto con el que toca el laser
	ld a,c			;6152
	ld (0f2cch),a		;6153   ; segundo punto con el que toca el laser
	ret			;6156
apunta_a_este:
	ld a,(iy+001h)		;6157   ; sus marcas
	and 0a0h		;615a   ; en marcha y en la pantalla
	cp 0a0h		;615c
	jr nz,apunta_otra		;615e
	ld l,(iy+012h)		;6160   ; su columna, por dos
	ld h,(iy+013h)		;6163   ; su columna, el bit 8
	add hl,hl			;6166
	ex de,hl			;6167
	ld l,(ix+012h)		;6168   ; la de Thexder, por dos y una mas: el centro
	ld h,(ix+013h)		;616b   ; su columna, el bit 8
	add hl,hl			;616e
	inc l			;616f
	or a			;6170
	sbc hl,de		;6171
	ld a,l			;6173   ; lo que hay en medio
	push af			;6174
	add a,080h		;6175   ; a que lado
	bit 1,(ix+001h)		;6177   ; solo vale el lado al que mira
	jr z,apunta_lado_derecho		;617b
	cp 080h		;617d   ; a la izquierda
	jr nc,apunta_vale		;617f
	pop af			;6181
	jr apunta_otra		;6182
apunta_lado_derecho:
	cp 080h		;6184
	jr c,apunta_vale		;6186
	pop af			;6188
	jr apunta_otra		;6189
apunta_vale:
	push iy		;618b   ; la proxima vez empieza por el siguiente
	pop hl			;618d
	ld de,00020h		;618e
	add hl,de			;6191
	ld (0f2c2h),hl		;6192   ; por que enemigo sigue buscando el laser
	ld c,000h		;6195
	pop af			;6197
	jr nc,apunta_filas		;6198
	set 0,c		;619a   ; bit 0 de C: esta a la derecha
	neg		;619c   ; sin signo
apunta_filas:
	ex af,af'			;619e
	ld l,(ix+014h)		;619f   ; lo mismo con las filas
	ld h,000h		;61a2
	add hl,hl			;61a4
	ex de,hl			;61a5
	ld l,(iy+014h)		;61a6   ; su fila
	ld h,000h		;61a9
	add hl,hl			;61ab
	or a			;61ac
	sbc hl,de		;61ad
	ld a,l			;61af
	jr nc,apunta_mayor		;61b0
	set 1,c		;61b2   ; bit 1: esta por encima
	neg		;61b4
apunta_mayor:
	ld h,a			;61b6   ; filas por 256, para dividir
	ld l,000h		;61b7
	ex af,af'			;61b9
	ld d,000h		;61ba
	ld e,a			;61bc
	ex af,af'			;61bd
	cp e			;61be   ; cual de las dos es mayor?
	jr c,apunta_limite		;61bf
	set 2,c		;61c1   ; bit 2: mas de alto que de lado
	ld h,e			;61c3
	ld e,a			;61c4
apunta_limite:
	ld a,c			;61c5
	cp 004h		;61c6   ; por debajo y mas de alto que de lado
	jr z,apunta_demasiado		;61c8
	cp 005h		;61ca
	jr z,apunta_demasiado		;61cc
	jr apunta_divide		;61ce
apunta_demasiado:
	ld a,h			;61d0
	add a,a			;61d1   ; hacia abajo no dispara si la linea es mas vertical que dos a uno
	cp e			;61d2
	jr nc,apunta_divide		;61d3
	xor a			;61d5   ; no hay disparo
	ld (0e901h),a		;61d6   ; las marcas del primer trozo del laser: a cero
	ret			;61d9
apunta_divide:
	push bc			;61da
	call divide		;61db   ; la pendiente
	pop bc			;61de
	ld (0f2b9h),hl		;61df   ; la pendiente del laser
	ex de,hl			;61e2
	ld hl,062d7h		;61e3   ; ocho pendientes
	ld b,008h		;61e6
apunta_pendiente:		; Cual de las ocho es
	ld a,e			;61e8
	sub (hl)			;61e9
	inc hl			;61ea
	ld a,d			;61eb
	sbc a,(hl)			;61ec
	dec hl			;61ed
	jr c,apunta_dibujo		;61ee   ; menor que esta
	inc hl			;61f0
	inc hl			;61f1
	djnz apunta_pendiente		;61f2
apunta_dibujo:
	ld a,008h		;61f4
	sub b			;61f6
	add a,a			;61f7   ; cuatro letras por sprite
	add a,a			;61f8
	bit 2,c		;61f9
	jr z,apunta_reflejo		;61fb
	ld b,a			;61fd   ; pasa al otro octavo de vuelta
	ld a,040h		;61fe
	sub b			;6200
apunta_reflejo:
	bit 0,c		;6201
	jr z,apunta_reflejo_2		;6203
	bit 1,c		;6205
	jr nz,apunta_guarda		;6207
	jr apunta_espejo		;6209
apunta_reflejo_2:
	bit 1,c		;620b
	jr z,apunta_guarda		;620d
apunta_espejo:
	ld b,a			;620f
	ld a,040h		;6210
	sub b			;6212
	add a,040h		;6213   ; los dibujos en espejo van detras
	and 07fh		;6215
apunta_guarda:
	ld (0f2beh),a		;6217   ; el dibujo del laser
	push bc			;621a
	cp 041h		;621b   ; mas de media vuelta: por el otro lado
	ld e,a			;621d
	jr c,apunta_boca		;621e
	ex af,af'			;6220
	ld a,080h		;6221
	sub e			;6223
	ld e,a			;6224
	jr apunta_boca_ya		;6225
apunta_boca:
	ex af,af'			;6227
apunta_boca_ya:
	srl e		;6228   ; dos bytes por cada cuatro
	ld d,000h		;622a
	ld hl,062e7h		;622c   ; donde mira si ha tocado algo: dos puntos del sprite, media cifra cada coordenada
	add hl,de			;622f
	ld d,(hl)			;6230
	inc hl			;6231
	ld e,(hl)			;6232
	ex af,af'			;6233
	jr c,boca_cruza		;6234
	ld a,005h		;6236   ; segun el cuadrante
	cp c			;6238
	jr z,boca_en_espejo		;6239
	inc a			;623b
	cp c			;623c
	jr z,boca_en_espejo		;623d
	ld a,d			;623f   ; ocho puntos mas abajo
	add a,008h		;6240
	ld d,a			;6242
	ld a,e			;6243
	sub 008h		;6244
	ld e,a			;6246
	jr boca_cruza		;6247
boca_en_espejo:
	ld a,d			;6249
	and 0f0h		;624a
	ld b,a			;624c
	ld a,d			;624d   ; la media cifra baja se da la vuelta
	ld d,b			;624e
	and 00fh		;624f
	neg		;6251   ; 16 menos ella
	add a,010h		;6253
	or d			;6255   ; y con la alta de antes
	ld d,a			;6256
	ld a,e			;6257   ; lo mismo con la X
	and 0f0h		;6258
	ld b,a			;625a
	ld a,e			;625b
	ld e,b			;625c
	and 00fh		;625d
	sub 008h		;625f   ; 8 menos...
	neg		;6261
	add a,008h		;6263   ; ...y 8 mas
	or e			;6265
	ld e,a			;6266   ; los dos puntos, ya en espejo
boca_cruza:
	pop bc			;6267
	push bc			;6268
	ld a,c			;6269
	or a			;626a
	jr z,boca_cambia		;626b
	cp 004h		;626d
	jr z,boca_cambia		;626f
	cp 005h		;6271   ; vertical hacia abajo
	jr z,boca_cambia		;6273
	cp 001h		;6275   ; hacia la derecha y sin desviarse
	jr nz,boca_guarda		;6277
	ld a,(0f2beh)		;6279   ; a la derecha del todo
	or a			;627c
	jr z,boca_guarda		;627d
boca_cambia:
	ld a,d			;627f   ; los dos puntos, al reves
	ld d,e			;6280
	ld e,a			;6281
boca_guarda:
	ld a,d			;6282
	ld (0f2cbh),a		;6283   ; primer punto con el que toca el laser
	ld a,e			;6286
	ld (0f2cch),a		;6287   ; segundo punto con el que toca el laser
	pop bc			;628a
	ld hl,(0f2b9h)		;628b   ; la pendiente del laser
	add hl,hl			;628e   ; por 16: lo que avanza cada trozo del laser
	add hl,hl			;628f
	add hl,hl			;6290
	add hl,hl			;6291
	bit 1,c		;6292   ; hacia arriba o hacia abajo?
	jr z,avanza_mira		;6294
avanza_al_reves:
	ld a,007h		;6296
	cp c			;6298
	jr z,avanza_mira		;6299
	xor a			;629b   ; cero menos HL: hacia el otro lado
	sub l			;629c
	ld l,a			;629d
	sbc a,a			;629e   ; el acarreo, al byte alto
	sub h			;629f
	ld h,a			;62a0
	jr avanza_lado		;62a1
avanza_mira:
	ld a,004h		;62a3
	cp c			;62a5
	jr z,avanza_al_reves		;62a6
avanza_lado:
	bit 0,c		;62a8
	jr z,avanza_izquierda		;62aa
	ld a,010h		;62ac   ; 16 puntos por trozo
	ld b,a			;62ae
	ld a,007h		;62af
	cp c			;62b1
	ld a,b			;62b2
	jr nz,avanza_apunta		;62b3
	neg		;62b5
avanza_apunta:
	ld b,000h		;62b7
	jr avanza_guarda		;62b9
avanza_izquierda:
	ld a,0f0h		;62bb   ; -16
	ld b,a			;62bd
	ld a,004h		;62be
	cp c			;62c0
	ld a,b			;62c1
	jr nz,avanza_apunta		;62c2
	neg		;62c4
	jr avanza_apunta		;62c6
avanza_guarda:
	ld (0f2b9h),hl		;62c8   ; la pendiente del laser
	ld (0f2b8h),a		;62cb   ; lo que avanza el laser hacia el otro lado
	ld a,b			;62ce
	ld (0f2b7h),a		;62cf   ; lo que avanza el laser en Y, o lo que le sobra
	ld a,c			;62d2
	ld (0f2c1h),a		;62d3   ; hacia donde sale: 1 a la derecha, 2 arriba, 4 mas de alto que de lado
	ret			;62d6

; ----------------------------------------------------------------------
; DATOS pendientes_del_laser: Los limites entre una inclinacion y la
;   siguiente, por 256: 13, 38, 64, 92, 121, 153, 190 y 232
;   0x62d7..0x62e7  (16 bytes)
DATA_pendientes_del_laser:
	defw 0000dh,00026h,00040h,0005ch,00079h,00099h,000beh,000e8h	; 62d7

; ----------------------------------------------------------------------
; DATOS bocas_del_laser: Dos puntos del sprite, Y y X en medias cifras, para
;   mirar si toca
;   0x62e7..0x6309  (34 bytes)
DATA_bocas_del_laser:
	defb 084h,08ch	; 62e7
	defb 084h,08ch	; 62e9
	defb 084h,06ch	; 62eb
	defb 084h,06ch	; 62ed
	defb 084h,05ch	; 62ef
	defb 094h,05ch	; 62f1
	defb 094h,04ch	; 62f3
	defb 0a4h,03ch	; 62f5
	defb 0b4h,03ch	; 62f7
	defb 0b4h,03bh	; 62f9
	defb 0b5h,03ah	; 62fb
	defb 0b5h,039h	; 62fd
	defb 0b6h,039h	; 62ff
	defb 0b6h,038h	; 6301
	defb 0b6h,038h	; 6303
	defb 0b7h,037h	; 6305
	defb 0b7h,037h	; 6307

; ======================================================================
; CODIGO 0x6309..0x6364  (91 bytes)
; ======================================================================


laser:		; Clase 2: el primer trozo del laser
	ld a,(0e300h)		;6309   ; la ficha de Thexder: su clase
	cp 001h		;630c   ; el robot
	jp z,laser_del_centro		;630e
	cp 007h		;6311   ; el avion
	jr nz,laser_apagado		;6313
	ld (ix+000h),002h		;6315   ; clase 2
	bit 7,(ix+001h)		;6319   ; no se dispara
	ret z			;631d
	res 6,(ix+001h)		;631e
	ld a,(0f2b4h)		;6322   ; las figuras 0 a 7 son los ocho rumbos
	cp 008h		;6325
	ret nc			;6327
	add a,a			;6328   ; ocho bytes por rumbo
	add a,a			;6329
	add a,a			;632a
	ld b,000h		;632b
	ld c,a			;632d
	ld hl,06364h		;632e
	add hl,bc			;6331
	call y_en_puntos		;6332   ; su Y
	add a,(hl)			;6335
	ld (ix+002h),a		;6336   ; su Y
	inc hl			;6339   ; X
	ld a,(hl)			;633a
	ld (ix+003h),a		;633b   ; su X
	inc hl			;633e   ; dibujo
	ld a,(hl)			;633f
	ld (ix+004h),a		;6340   ; su dibujo
	inc hl			;6343   ; lo que avanza hacia abajo
	ld a,(hl)			;6344
	ld (0f2b7h),a		;6345   ; lo que avanza el laser en Y, o lo que le sobra
	inc hl			;6348   ; y de lado
	ld a,(hl)			;6349
	ld (0f2b8h),a		;634a   ; lo que avanza el laser hacia el otro lado
	inc hl			;634d   ; los dos puntos con los que toca
	ld a,(hl)			;634e
	ld (0f2cbh),a		;634f   ; primer punto con el que toca el laser
	inc hl			;6352
	ld a,(hl)			;6353
	ld (0f2cch),a		;6354   ; segundo punto con el que toca el laser
	call laser_toca		;6357   ; ha tocado algo?
	ret			;635a
laser_apagado:
	res 7,(ix+001h)		;635b
	ld (ix+005h),000h		;635f   ; su color
	ret			;6363

; ----------------------------------------------------------------------
; DATOS laser_del_avion: Ocho bytes por rumbo: Y, X, dibujo, avance en Y,
;   avance en X, dos puntos para mirar si toca y uno de relleno
;   0x6364..0x63a4  (64 bytes)
DATA_laser_del_avion:
	defb 001h,090h,000h,000h,00fh,084h,08ch,000h	; 6364  ........
	defb 0f0h,087h,020h,0f0h,010h,0b4h,03ch,000h	; 636c  .. ...<.
	defb 0eeh,07dh,040h,0f0h,000h,0b7h,037h,000h	; 6374  .}@...7.
	defb 0f0h,071h,060h,0f0h,0f0h,0bch,034h,000h	; 637c  .q`...4.
	defb 001h,068h,000h,000h,0f1h,08ch,084h,000h	; 6384  .h......
	defb 00fh,069h,020h,00fh,0f1h,03ch,0b4h,000h	; 638c  .i ..<..
	defb 018h,07dh,040h,010h,000h,037h,0b7h,000h	; 6394  .}@..7..
	defb 00fh,08fh,060h,00fh,00fh,034h,0bch,000h	; 639c  ..`..4..

; ======================================================================
; CODIGO 0x63a4..0x6584  (480 bytes)
; ======================================================================


laser_sigue:		; Clase 3: los otros siete trozos, cada uno a partir del anterior
	ld hl,0e901h		;63a4   ; las marcas del primer trozo del laser
	ld a,(hl)			;63a7
	bit 7,(hl)		;63a8   ; no se dispara
	jr z,laser_sigue_apagado		;63aa
	bit 7,(ix-01fh)		;63ac   ; el de antes esta apagado: este tambien
	jr nz,laser_sigue_ya		;63b0
laser_sigue_apagado:
	res 7,(ix+001h)		;63b2
	ld (ix+005h),000h		;63b6   ; su color
	ret			;63ba
laser_sigue_ya:
	set 6,(ix+001h)		;63bb
	push ix		;63bf
	pop hl			;63c1
	inc hl			;63c2
	ld d,h			;63c3
	ld e,l			;63c4
	ld bc,0ffe0h		;63c5   ; copia la ficha de antes: marcas, sitio, dibujo y color
	add hl,bc			;63c8
	ld bc,00005h		;63c9
	ldir		;63cc
	ld a,(0e900h)		;63ce   ; la ficha del primer trozo del laser
	cp 002h		;63d1   ; el avion
	jr nz,laser_del_robot		;63d3
	ld a,(0f2b7h)		;63d5   ; avanza lo mismo
	add a,(ix+002h)		;63d8   ; su Y
	ld (ix+002h),a		;63db
	ld a,(0f2b8h)		;63de   ; lo que avanza el laser hacia el otro lado
	add a,(ix+003h)		;63e1   ; su X
	ld (ix+003h),a		;63e4
	jr laser_toca		;63e7
laser_del_robot:
	set 7,(ix+001h)		;63e9
	ld a,(0f2c1h)		;63ed   ; hacia donde sale: 1 a la derecha, 2 arriba, 4 mas de alto que de lado
	bit 2,a		;63f0   ; mas de alto que de lado?
	jr nz,laser_vertical		;63f2
	ld a,(0f2b8h)		;63f4   ; lo que avanza el laser hacia el otro lado
	add a,(ix+003h)		;63f7   ; su X
	ld (ix+003h),a		;63fa
	ld hl,(0f2b9h)		;63fd   ; la pendiente
	ld a,(0f2b7h)		;6400   ; lo que sobraba del trozo de antes
	ld e,a			;6403
	ld d,(ix+002h)		;6404   ; su Y
	add hl,de			;6407   ; avanza, con decimales
	ld a,l			;6408
	ld (0f2b7h),a		;6409   ; lo que avanza el laser en Y, o lo que le sobra
	ld (ix+002h),h		;640c   ; su Y
	jr laser_toca		;640f
laser_vertical:
	ld a,(0f2b8h)		;6411   ; lo que avanza el laser hacia el otro lado
	add a,(ix+002h)		;6414   ; su Y
	ld (ix+002h),a		;6417
	ld hl,(0f2b9h)		;641a   ; la pendiente
	ld a,(0f2b7h)		;641d   ; lo que avanza el laser en Y, o lo que le sobra
	ld e,a			;6420
	ld d,(ix+003h)		;6421   ; su X
	add hl,de			;6424
	ld a,l			;6425
	ld (0f2b7h),a		;6426   ; lo que avanza el laser en Y, o lo que le sobra
	ld (ix+003h),h		;6429   ; su X
laser_toca:
	res 6,(ix+001h)		;642c
	call fuera_el_que_salga		;6430   ; se ha salido de la pantalla?
	ld h,(ix+002h)		;6433   ; redondea su sitio a 16 puntos
	ld a,h			;6436
	and 00fh		;6437
	ld a,h			;6439   ; a menos de 4, a lo de abajo; si no, a lo de arriba
	cp 004h		;643a
	jr nc,laser_y_alta		;643c
	and 0f0h		;643e
	jr laser_x		;6440
laser_y_alta:
	or 00fh		;6442
laser_x:
	ld h,a			;6444
	ld l,(ix+003h)		;6445   ; su X
	ld a,l			;6448
	and 00fh		;6449
	ld a,l			;644b
	cp 004h		;644c
	jr nc,laser_x_alta		;644e
	and 0f0h		;6450
	jr laser_puntos		;6452
laser_x_alta:
	or 00fh		;6454
laser_puntos:
	ld l,a			;6456
	ld hl,0f2cbh		;6457   ; dos puntos del sprite
	ld b,002h		;645a   ; y se miran los dos
laser_punto:
	push hl			;645c
	push bc			;645d
	ld a,(hl)			;645e
	ld b,a			;645f
	and 00fh		;6460   ; la X
	ld c,(ix+003h)		;6462   ; su X
	add a,c			;6465
	ld c,a			;6466
	srl b		;6467   ; la Y
	srl b		;6469
	srl b		;646b
	srl b		;646d
	ld a,(ix+002h)		;646f   ; su Y
	add a,b			;6472
	ld b,a			;6473
	ld (0f2d2h),bc		;6474   ; el punto que se mira
	call letra_en_el_punto		;6478   ; que letra hay ahi
	pop bc			;647b
	dec a			;647c
	cp 003h		;647d   ; pared o suelo: se acaba el laser
	jp c,laser_pared		;647f
	inc a			;6482   ; cero, nada
	ld c,a			;6483
	and 0f0h		;6484   ; de la 10 en adelante, un enemigo
	jr nz,laser_da		;6486
	pop hl			;6488
	inc hl			;6489
	djnz laser_punto		;648a
	ret			;648c
laser_da:
	ld a,c			;648d   ; la letra dice en que cuarto del enemigo ha dado
	bit 1,a		;648e
	jr z,laser_da_esquina		;6490
	ld de,0ffdch		;6492   ; es la fila de abajo: una mas arriba
	add hl,de			;6495
laser_da_esquina:
	and 001h		;6496   ; y la columna
	ld c,a			;6498
	ld b,000h		;6499
	sbc hl,bc		;649b   ; la letra de arriba a la izquierda
	ld iy,0e320h		;649d   ; busca de quien es
	ld de,00020h		;64a1
	ld b,02ah		;64a4   ; 42 fichas
laser_busca:
	ld a,(iy+017h)		;64a6   ; donde cae en la zona de juego
	cp l			;64a9
	jr nz,laser_busca_otro		;64aa
	ld a,(iy+018h)		;64ac   ; donde cae, la parte alta
	cp h			;64af
	jr nz,laser_busca_otro		;64b0
	ld a,(iy+000h)		;64b2   ; libre
	or a			;64b5
	jr z,laser_busca_otro		;64b6
	ld a,(iy+001h)		;64b8   ; sus marcas
	and 0e0h		;64bb   ; en marcha y en la pantalla
	cp 0e0h		;64bd
	jr nz,laser_busca_otro		;64bf
	ld a,(iy+019h)		;64c1   ; los golpes que aguanta
	or a			;64c4   ; le quedan golpes?
	jr z,laser_destruye		;64c5
	dec (iy+019h)		;64c7   ; uno menos
	ld a,(iy+01fh)		;64ca   ; sus puntos, y si va disfrazado
	res 4,a		;64cd   ; y si iba disfrazado de pared, se descubre
	ld (iy+01fh),a		;64cf   ; sus puntos, y si va disfrazado
	jr laser_tocado		;64d2
laser_destruye:
	push ix		;64d4
	push iy		;64d6
	pop ix		;64d8
	call borra_del_plano		;64da   ; fuera del plano
	pop ix		;64dd
	xor a			;64df   ; la ficha, libre
	ld (iy+000h),a		;64e0   ; su clase
	ld (iy+001h),a		;64e3   ; sus marcas
	ld l,(iy+01bh)		;64e6   ; su linea en la lista
	ld h,(iy+01ch)		;64e9   ; su linea en la lista, la parte alta
	ld (hl),0fdh		;64ec   ; FD en la lista: no vuelve a salir
	ld a,(iy+01dh)		;64ee   ; su tipo
	cp 02ah		;64f1   ; el trozo de pared
	jr z,laser_pared		;64f3   ; se va sin mas
	ld a,(iy+01fh)		;64f5   ; sus puntos, y si va disfrazado
	and 00fh		;64f8   ; sus puntos
	call suma_puntos		;64fa   ; al marcador
	ld a,004h		;64fd   ; sonido 4
	call suena		;64ff   ; que suene
	ld a,(iy+01eh)		;6502   ; lo que da
	ld c,a			;6505   ; la mitad alta
	and 0f0h		;6506
	srl a		;6508
	srl a		;650a
	srl a		;650c
	srl a		;650e
	ld b,a			;6510
	ld a,(0f2deh)		;6511   ; a la energia
	add a,b			;6514
	ld (0f2deh),a		;6515   ; la energia que hay que sumar o quitar en esta vuelta
	ld a,c			;6518   ; la baja, al tope
	and 00fh		;6519
	call sube_tope		;651b   ; y al tope
	jr laser_tocado		;651e
laser_busca_otro:
	add iy,de		;6520
	djnz laser_busca		;6522
laser_tocado:
	pop hl			;6524
pon_estallido:		; El siguiente de los cinco
	ld a,(0f2d1h)		;6525   ; cual de los cinco estallidos toca
	cp 005h		;6528   ; en rueda
	jr c,pon_estallido_ya		;652a
	xor a			;652c
pon_estallido_ya:
	inc a			;652d
	ld (0f2d1h),a		;652e   ; cual de los cinco estallidos toca
	dec a			;6531
	add a,a			;6532
	ld e,a			;6533
	ld d,000h		;6534
	ld hl,06584h		;6536   ; cual de los cinco
	add hl,de			;6539
	ld a,(hl)			;653a
	inc hl			;653b
	ld h,(hl)			;653c
	ld l,a			;653d
	push hl			;653e
	pop iy		;653f
	ld hl,05da8h		;6541   ; cinco dibujos
	ld (iy+00eh),l		;6544   ; sus figuras
	ld (iy+00fh),h		;6547   ; sus figuras, la parte alta
	ld (iy+00ah),001h		;654a   ; una vuelta cada uno
	ld (iy+009h),001h		;654e   ; vueltas hasta la figura siguiente
	ld (iy+00bh),001h		;6552   ; por que figura va
	ld (iy+00ch),005h		;6556   ; cuantas figuras tiene
	ld (iy+004h),080h		;655a   ; el sprite 80
	ld (iy+005h),006h		;655e   ; rojo; la interrupcion lo cambia
	ld a,(ix+002h)		;6562   ; en el sitio del laser
	ld (iy+002h),a		;6565
	ld a,(ix+003h)		;6568   ; su X
	ld (iy+003h),a		;656b
	set 7,(iy+001h)		;656e   ; en marcha
	jr laser_se_acaba		;6572
laser_pared:
	pop hl			;6574
laser_se_acaba:
	ld a,(0f2d0h)		;6575   ; que tercios hay que refrescar; bit 7, esta explotando
	bit 7,a		;6578   ; si es la explosion de Thexder, no hay laser que apagar
	ret nz			;657a
	res 7,(ix+001h)		;657b   ; este trozo se apaga, y con el los que van detras
	ld (ix+002h),0e0h		;657f   ; su Y
	ret			;6583

; ----------------------------------------------------------------------
; DATOS fichas_de_estallidos: Las cinco: E860, E880, E8A0, E8C0 y E8E0
;   0x6584..0x658e  (10 bytes)
DATA_fichas_de_estallidos:
	defw 0e860h,0e880h,0e8a0h,0e8c0h,0e8e0h	; 6584

; ======================================================================
; CODIGO 0x658e..0x6728  (410 bytes)
; ======================================================================


laser_del_centro:		; Clase 4: el primer trozo, el que tapa Thexder
	ld a,(0e300h)		;658e   ; la ficha de Thexder: su clase
	cp 007h		;6591
	jp z,laser		;6593   ; el avion
	cp 001h		;6596
	jp nz,laser_apagado		;6598   ; ni robot ni avion
	ld (ix+000h),004h		;659b   ; clase 4
	bit 7,(ix+001h)		;659f   ; sus marcas
	ret z			;65a3
	call y_en_puntos		;65a4   ; a la altura de Thexder
	ld (ix+002h),a		;65a7   ; su Y
	ld (ix+003h),07ch		;65aa   ; en el centro
	call fuera_el_que_salga		;65ae
	ld l,000h		;65b1
	ld h,a			;65b3
	ld (0f2bfh),hl		;65b4   ; donde empieza el laser
	ld a,(0f2beh)		;65b7   ; el dibujo que ha elegido apunta
	ld (ix+004h),a		;65ba   ; su dibujo
	ld a,(0f2c1h)		;65bd   ; recto?
	or a			;65c0
	jr z,laser_del_centro_2		;65c1
	cp 002h		;65c3
	jr nz,laser_del_centro_sigue		;65c5
laser_del_centro_2:
	dec (ix+003h)		;65c7   ; un punto a la izquierda
laser_del_centro_sigue:
	jp laser_del_robot		;65ca
letra_en_el_punto:		; La letra que hay en la Y de B y la X de C
	ld a,b			;65cd
	cp 098h		;65ce   ; por debajo de la zona de juego
	jr c,letra_ahi		;65d0
	cp 0f8h		;65d2
	jr c,letra_ahi		;65d4
	xor a			;65d6   ; nada
	ret			;65d7
letra_ahi:
	srl a		;65d8   ; entre ocho y por dos
	srl a		;65da
	and 0feh		;65dc
	ld e,a			;65de
	ld d,000h		;65df
	ld hl,0ee00h		;65e1   ; la tabla de filas
	add hl,de			;65e4
	ld e,(hl)			;65e5
	inc hl			;65e6
	ld d,(hl)			;65e7
	ld hl,0ead8h		;65e8   ; la zona de juego: 21 filas de 36 letras
	add hl,de			;65eb
	ld d,000h		;65ec
	ld a,c			;65ee
	ld e,a			;65ef
	srl e		;65f0   ; entre ocho
	srl e		;65f2
	srl e		;65f4
	add hl,de			;65f6
	ld a,(0f2b1h)		;65f7   ; las letras que sobran por la izquierda
	and 003h		;65fa
	ld e,a			;65fc
	add hl,de			;65fd
	ld a,(hl)			;65fe
	ret			;65ff

; ----------------------------------------------------------------------
; ===== PORTADA =====
; ----------------------------------------------------------------------
portada:
	call borra_todo		;6600
	call enciende_pantalla		;6603
	ld a,003h		;6606   ; sonido 3: la misma musica que en la partida
	call suena		;6608   ; que suene
	ld b,00fh		;660b   ; quince pasos
portada_sube:		; El logotipo sube desde abajo
	ld hl,0ffe0h		;660d   ; una fila mas arriba
	ld de,(0f2dah)		;6610   ; lo que ha subido el logotipo
	add hl,de			;6614
	ld (0f2dah),hl		;6615   ; lo que ha subido el logotipo
	push bc			;6618
	ld b,005h		;6619   ; las cinco lineas del logotipo
	ld hl,0672eh		;661b
	call pinta_textos		;661e   ; los textos
	ld hl,0f29ah		;6621   ; interrupciones que van en esta vuelta
portada_espera:
	ld a,(hl)			;6624
	cp 002h		;6625   ; dos cuadros por paso
	jr c,portada_espera		;6627
	xor a			;6629
	ld (hl),a			;662a
	pop bc			;662b
	djnz portada_sube		;662c
	ld e,004h		;662e
	call espera		;6630   ; un momento
	ld b,008h		;6633   ; ahora, con los tres textos
	ld hl,0672eh		;6635
	call pinta_textos		;6638   ; los textos
	ld a,(0f2e9h)		;663b   ; con el truco no hay record
	bit 0,a		;663e
	call z,mira_record		;6640
	call pinta_record		;6643
	xor a			;6646   ; puntos a cero
	ld hl,0f282h		;6647   ; los puntos, en decimal
	ld (hl),a			;664a
	ld de,0f283h		;664b   ; los puntos, segundo byte
	ld bc,00003h		;664e
	ldir		;6651
	ld (0f2d0h),a		;6653   ; que tercios hay que refrescar; bit 7, esta explotando
	ld (0f2ddh),a		;6656   ; lo que queda de escudo
	ld (0f2e9h),a		;6659   ; si se ha usado el truco
	ld (0f2eeh),a		;665c   ; esto solo borra la mitad: la otra, en 0x6682
	ld hl,0e320h		;665f   ; la primera ficha de enemigo
	ld (0f2c2h),hl		;6662   ; por que enemigo sigue buscando el laser
	ld hl,00039h		;6665   ; 57 columnas: no se llega a ver
	ld (0f2b1h),hl		;6668   ; columna de la izquierda de la pantalla
	ld (0f2b3h),a		;666b   ; fila de arriba de la pantalla
	ld a,000h		;666e   ; nivel 1
	ld (0f2d8h),a		;6670   ; el nivel, de 0 a 9
	ld (0f2edh),a		;6673   ; el numero de nivel que se ensena, menos uno
	ld hl,00064h		;6676   ; 100 de energia y 100 de tope
	ld (0f2d4h),hl		;6679   ; la energia
	ld (0f2d6h),hl		;667c   ; el tope de energia, ENMAX
	ld hl,00000h		;667f   ; ninguna vuelta completa
	ld (0f2eeh),hl		;6682   ; lo que se descuenta del tiempo, 128 por vuelta completa
portada_boton:
	call mira_disparo		;6685
	jr z,portada_boton		;6688
	call apaga_musica		;668a   ; la musica se va apagando
	ld hl,00000h		;668d
	ld (0f2dah),hl		;6690   ; los textos, sin subir
	ld b,003h		;6693   ; el marcador
	ld hl,06728h		;6695
	call pinta_textos		;6698   ; los textos
	ld hl,03800h		;669b
	ld bc,00160h		;669e   ; once filas: solo borra el logotipo hasta media pantalla
	xor a			;66a1
	jp llena_vram		;66a2   ; todas iguales
mira_disparo:		; Cero mientras no se pulse un boton de nuevo
	ld a,(0f281h)		;66a5   ; las marcas de la partida: bit 1, se acabo; bit 6, los diez niveles; bit 7, boton suelto
	bit 7,a		;66a8   ; bit 7: ya se habia soltado
	jr nz,disparo_mira		;66aa
	call boton_pulsado		;66ac
	jr nz,disparo_no		;66af
	set 7,a		;66b1   ; suelto
	ld (0f281h),a		;66b3   ; las marcas de la partida: bit 1, se acabo; bit 6, los diez niveles; bit 7, boton suelto
disparo_no:
	xor a			;66b6
	ret			;66b7
disparo_mira:
	call boton_pulsado		;66b8
	ret z			;66bb
	ld a,(0f281h)		;66bc   ; las marcas de la partida: bit 1, se acabo; bit 6, los diez niveles; bit 7, boton suelto
	res 7,a		;66bf   ; atendido
	ld (0f281h),a		;66c1   ; las marcas de la partida: bit 1, se acabo; bit 6, los diez niveles; bit 7, boton suelto
	ret			;66c4
boton_pulsado:
	halt			;66c5   ; un cuadro
	call lee_mando		;66c6   ; el mando y las teclas
	ld a,(0f280h)		;66c9   ; los botones y direcciones, a 0 lo pulsado
	and 030h		;66cc   ; cualquiera de los dos
	cp 030h		;66ce
	ret			;66d0
pinta_textos:		; B textos de la lista HL
	push bc			;66d1
	ld e,(hl)			;66d2
	inc hl			;66d3
	ld d,(hl)			;66d4
	inc hl			;66d5
	push hl			;66d6
	ex de,hl			;66d7
	ld c,(hl)			;66d8   ; cuantas letras
	inc hl			;66d9
	ld b,000h		;66da
	ld e,(hl)			;66dc   ; en que sitio de la VRAM
	inc hl			;66dd
	ld d,(hl)			;66de
	inc hl			;66df
	push bc			;66e0
	ex de,hl			;66e1
	ld bc,(0f2dah)		;66e2   ; lo que ha subido el logotipo
	ld a,b			;66e6
	or c			;66e7
	jr nz,pinta_texto_movido		;66e8   ; si no sube, sin mas
	scf			;66ea   ; que se pinte
	jr pinta_texto_ya		;66eb
pinta_texto_movido:
	add hl,bc			;66ed
	push hl			;66ee
	ld bc,03aa0h		;66ef   ; no por encima del marcador
	or a			;66f2
	sbc hl,bc		;66f3
	pop hl			;66f5
pinta_texto_ya:
	ex de,hl			;66f6
	pop bc			;66f7
	jr nc,pinta_texto_otro		;66f8   ; aun no asoma
	call ram_a_vram		;66fa   ; a la VRAM
pinta_texto_otro:
	pop hl			;66fd
	pop bc			;66fe
	djnz pinta_textos		;66ff
	ret			;6701
clave_wao:		; W, A, O y SELECT, y ninguna mas de esas cuatro filas del teclado
	ld a,002h		;6702   ; fila 2...
	call 00141h		;6704   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cp 0bfh		;6707   ; ...A
	ret nz			;6709
	ld a,004h		;670a   ; fila 4...
	call 00141h		;670c   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cp 0efh		;670f   ; ...O
	ret nz			;6711
	ld a,005h		;6712   ; fila 5...
	call 00141h		;6714   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cp 0efh		;6717   ; ...W
	ret nz			;6719
	ld a,007h		;671a   ; fila 7...
	call 00141h		;671c   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	cp 0bfh		;671f   ; ...SELECT
	ret nz			;6721
	ld a,001h		;6722   ; una vez por partida
	ld (0f2e9h),a		;6724   ; si se ha usado el truco
	ret			;6727

; ----------------------------------------------------------------------
; DATOS lista_de_textos: Tres del marcador, cinco lineas del logotipo y los
;   tres de la portada
;   0x6728..0x673e  (22 bytes)
DATA_lista_de_textos:
	defw 0673eh,0675fh,06781h,067a2h,067bah,067d2h,067eah,06802h,0681ah,06836h,06841h	; 6728

; ----------------------------------------------------------------------
; DATOS textos: Cuantas letras, sitio en la VRAM y las letras. H y Q juntas
;   son "H.", y S y Q, "S."
;   0x673e..0x6855  (279 bytes)
DATA_textos:
	defb 01eh,0a1h,03ah,045h,04eh,045h,052h,047h,059h,03bh,03ch,03ch,03ch,03ch,03eh,03eh	; 673e  ..:ENERGY;<<<<>>
	defb 03eh,03eh,03eh,03dh,03dh,03dh,03dh,03dh,03dh,03dh,03dh,03dh,03fh,031h,030h,030h	; 674e  >>>=========?100
	defb 03ah,01fh,0c0h,03ah,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,053h,048h	; 675e  :..:..........SH
	defb 049h,045h,04ch,044h,000h,04fh,046h,046h,000h,04ch,045h,056h,045h,04ch,000h,000h	; 676e  IELD.OFF.LEVEL..
	defb 030h,031h,000h,01eh,0e1h,03ah,053h,043h,04fh,052h,045h,000h,030h,030h,030h,030h	; 677e  01...:SCORE.0000
	defb 030h,030h,030h,030h,030h,000h,000h,000h,000h,000h,045h,04eh,04dh,041h,058h,000h	; 678e  00000.....ENMAX.
	defb 031h,030h,030h,03ah,015h,0a6h,03ah,060h,061h,062h,060h,066h,062h,060h,061h,062h	; 679e  100:..:`ab`fb`ab
	defb 063h,064h,065h,060h,067h,068h,060h,061h,062h,060h,061h,069h,015h,0c6h,03ah,06ah	; 67ae  cde`gh`ab`ai..:j
	defb 020h,020h,06ch,06bh,06dh,06ah,06eh,06fh,070h,071h,072h,06ch,073h,06dh,06ah,06eh	; 67be    lkmjnopqrlsmjn
	defb 06fh,06ah,074h,075h,015h,0e6h,03ah,077h,020h,020h,077h,078h,079h,077h,07ah,07bh	; 67ce  ojtu..:w  wxywz{
	defb 07dh,07eh,07fh,077h,07ch,079h,077h,07ah,07bh,077h,080h,081h,015h,006h,03bh,082h	; 67de  }~.w|ywz{w....;.
	defb 083h,084h,085h,086h,087h,085h,083h,084h,088h,089h,08ah,085h,08bh,08ch,085h,083h	; 67ee  ................
	defb 084h,085h,08dh,08eh,015h,026h,03bh,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 67fe  .....&;.........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h,084h,03bh,043h	; 680e  ..............;C
	defb 04fh,050h,059h,052h,049h,047h,048h,054h,000h,040h,031h,039h,038h,036h,000h,047h	; 681e  OPYRIGHT.@1986.G
	defb 041h,04dh,045h,000h,041h,052h,054h,053h,008h,027h,03ch,048h,049h,05fh,053h,043h	; 682e  AME.ARTS.'<HI_SC
	defb 04fh,052h,045h,011h,0ceh,03bh,048h,051h,047h,04fh,044h,041h,049h,000h,000h,053h	; 683e  ORE..;HQGODAI..S
	defb 051h,055h,045h,053h,041h,04bh,041h	; 684e

; ----------------------------------------------------------------------
; DATOS registros_repetidos: Los mismos ocho bytes que 0x6A16 y un F3. Ninguna
;   instruccion los lee
;   0x6855..0x685e  (9 bytes)
DATA_registros_repetidos:
	defb 002h,082h,00eh,0ffh,003h,076h,003h,001h,0f3h	; 6855  .....v...

; ======================================================================
; CODIGO 0x685e..0x6a16  (440 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== DIBUJOS =====
; ----------------------------------------------------------------------
carga_thexder:		; Las figuras de Thexder: las que miran a la derecha estan en la ROM y las otras se hacen en espejo
	ld hl,06d7fh		;685e   ; sueltas de su compresion
	ld de,0ce58h		;6861   ; el plano del nivel, o un sitio de paso
	call suelta		;6864   ; sin comprimir
	ld hl,0ce58h		;6867   ; el plano del nivel, o un sitio de paso
	ld de,0c000h		;686a   ; la RAM de los dibujos
	ld a,005h		;686d   ; cinco figuras de avion
separa_aviones:
	ld bc,00090h		;686f   ; 72 bytes de dibujo y 72 de color
	ldir		;6872
	ld bc,00048h		;6874   ; deja 72 para el espejo
	ex de,hl			;6877
	add hl,bc			;6878
	ex de,hl			;6879
	dec a			;687a
	jr nz,separa_aviones		;687b
	ld a,009h		;687d   ; nueve de robot
separa_robots:
	ld bc,000c0h		;687f   ; 96 y 96
	ldir		;6882
	ld bc,00060h		;6884   ; y 96 para el espejo
	ex de,hl			;6887
	add hl,bc			;6888
	ex de,hl			;6889
	dec a			;688a
	jr nz,separa_robots		;688b
	ld ix,0c000h		;688d   ; de aqui
	ld iy,0c090h		;6891   ; aqui
	ld b,005h		;6895
espejo_avion:
	push bc			;6897
	ld c,003h		;6898   ; tres filas
	call espejo		;689a
	pop bc			;689d
	ld de,00090h		;689e   ; la figura siguiente
	add ix,de		;68a1
	add iy,de		;68a3
	djnz espejo_avion		;68a5
	ld de,00030h		;68a7   ; los robots ocupan mas: su hueco esta 48 bytes mas alla
	add iy,de		;68aa
	ld b,009h		;68ac
espejo_robot:
	push bc			;68ae
	ld c,004h		;68af   ; cuatro filas
	call espejo		;68b1
	pop bc			;68b4
	ld de,000c0h		;68b5
	add ix,de		;68b8
	add iy,de		;68ba
	djnz espejo_robot		;68bc
carga_avion_abajo:		; La figura del avion hacia abajo, que va aparte
	ld hl,073e4h		;68be
	ld de,0ea00h		;68c1   ; un sitio de paso
	call suelta		;68c4   ; sin comprimir
	ld hl,0ea00h		;68c7   ; un sitio de paso
	ld de,0c240h		;68ca   ; en su sitio
	ld bc,00048h		;68cd   ; solo el dibujo; los colores se quedan en EA48
	ldir		;68d0
	ret			;68d2
espejo:		; Una fila de tres letras, al reves
	ld b,008h		;68d3   ; ocho lineas
espejo_linea:
	push bc			;68d5
	ld d,(ix+000h)		;68d6   ; las tres letras, 24 bits
	ld e,(ix+008h)		;68d9
	ld a,(ix+010h)		;68dc
	ld b,018h		;68df
espejo_bit:
	srl d		;68e1   ; salen por la derecha y entran por la derecha
	rr e		;68e3   ; pasa al segundo byte
	rra			;68e5   ; y al tercero
	rl (iy+010h)		;68e6   ; el que sale entra por la derecha del otro lado
	rl (iy+008h)		;68ea
	rl (iy+000h)		;68ee
	djnz espejo_bit		;68f2   ; veinticuatro veces
	pop bc			;68f4
	inc ix		;68f5
	inc iy		;68f7
	djnz espejo_linea		;68f9
	ld de,00010h		;68fb
	add ix,de		;68fe
	add iy,de		;6900
	dec c			;6902
	jr nz,espejo		;6903
	ret			;6905
prepara_video:
	ld a,(0f2ach)		;6906   ; copia del registro 1 y permiso para la interrupcion
	set 2,a		;6909   ; bit 2: la interrupcion no toca la VRAM
	ld (0f2ach),a		;690b   ; copia del registro 1 y permiso para la interrupcion
	call calla_todo		;690e
	call 0013eh		;6911   ; BIOS RDVDP - Reads VDP status register | que no quede una interrupcion a medias
	ld hl,06a16h		;6914   ; los ocho registros
	ld c,000h		;6917
	ld b,008h		;6919
prepara_registro:
	push bc			;691b
	ld b,(hl)			;691c
	call 00047h		;691d   ; BIOS WRTVDP - Writes data in the VDP-register
	pop bc			;6920
	inc c			;6921
	inc hl			;6922
	djnz prepara_registro		;6923
	ld hl,07692h		;6925   ; letras y logotipo
	ld de,0ce58h		;6928   ; el plano del nivel, o un sitio de paso
	call suelta		;692b   ; sin comprimir
	ld hl,0ce58h		;692e   ; 159 letras
	ld bc,004f8h		;6931
	ld de,00000h		;6934   ; en los tres tercios
	push hl			;6937
	push bc			;6938
	call ram_a_vram		;6939   ; a la VRAM
	pop bc			;693c
	pop hl			;693d
	ld de,00800h		;693e
	push hl			;6941
	push bc			;6942
	call ram_a_vram		;6943   ; a la VRAM
	pop bc			;6946
	pop hl			;6947
	ld de,01000h		;6948
	call ram_a_vram		;694b   ; a la VRAM
	ld hl,078b8h		;694e   ; y sus colores
	ld de,0ce58h		;6951   ; el plano del nivel, o un sitio de paso
	call suelta		;6954   ; sin comprimir
	ld hl,0ce58h		;6957   ; el plano del nivel, o un sitio de paso
	ld de,02000h		;695a
	ld bc,004f8h		;695d
	push hl			;6960
	push bc			;6961
	call ram_a_vram		;6962   ; a la VRAM
	pop bc			;6965
	pop hl			;6966
	ld de,02800h		;6967
	push hl			;696a
	push bc			;696b
	call ram_a_vram		;696c   ; a la VRAM
	pop bc			;696f
	pop hl			;6970
	ld de,03000h		;6971
	call ram_a_vram		;6974   ; a la VRAM
	ld hl,074e8h		;6977   ; los sprites, con otra marca de compresion
	ld de,0ce58h		;697a   ; el plano del nivel, o un sitio de paso
	call suelta_con_55		;697d
	ld hl,0ce58h		;6980   ; el plano del nivel, o un sitio de paso
	exx			;6983
	ld hl,06a1eh		;6984   ; que sprite es cada uno
prepara_sprite:
	ld a,(hl)			;6987
	inc a			;6988   ; FF: el final
	or a			;6989
	jr z,prepara_estallidos		;698a
	dec a			;698c
	ex af,af'			;698d
	inc hl			;698e
	ld a,(hl)			;698f   ; el que va en espejo
	inc hl			;6990
	push hl			;6991
	or a			;6992   ; 0: no tiene
	jr z,prepara_sprite_ya		;6993
	call sprite_en_espejo		;6995
prepara_sprite_ya:
	ex af,af'			;6998
	call sitio_del_sprite		;6999   ; su sitio en la VRAM
	push de			;699c
	exx			;699d
	pop de			;699e
	ld bc,00020h		;699f   ; 32 bytes
	push hl			;69a2
	call ram_a_vram		;69a3   ; a la VRAM
	pop hl			;69a6
	ld de,00020h		;69a7
	add hl,de			;69aa
	exx			;69ab
	pop hl			;69ac
	jr prepara_sprite		;69ad
prepara_estallidos:
	ld hl,0d078h		;69af   ; los ocho ultimos: estallidos y escudo
	ld de,01c00h		;69b2   ; sprites 80 a 9C
	ld bc,00100h		;69b5
	call ram_a_vram		;69b8   ; a la VRAM
	ld a,(0f2ach)		;69bb   ; copia del registro 1 y permiso para la interrupcion
	res 2,a		;69be
	ld (0f2ach),a		;69c0   ; copia del registro 1 y permiso para la interrupcion
	ret			;69c3
sprite_en_espejo:
	exx			;69c4
	push hl			;69c5
	exx			;69c6
	pop de			;69c7
	push af			;69c8
	ld hl,0e800h		;69c9   ; un sitio de paso
	ld b,020h		;69cc   ; 32 lineas
sprite_espejo_linea:
	ld a,(de)			;69ce
	rla			;69cf   ; de izquierda a derecha, los ocho bits
	rr c		;69d0
	rla			;69d2
	rr c		;69d3
	rla			;69d5
	rr c		;69d6
	rla			;69d8
	rr c		;69d9
	rla			;69db
	rr c		;69dc
	rla			;69de
	rr c		;69df
	rla			;69e1
	rr c		;69e2
	rla			;69e4
	rr c		;69e5
	ld (hl),c			;69e7
	inc hl			;69e8
	inc de			;69e9
	djnz sprite_espejo_linea		;69ea
	pop af			;69ec
	call sitio_del_sprite		;69ed   ; su sitio en la VRAM
	ld hl,0e810h		;69f0   ; y las dos mitades cambiadas
	push de			;69f3
	ld bc,00010h		;69f4
	call ram_a_vram		;69f7   ; a la VRAM
	pop de			;69fa
	ld hl,00010h		;69fb
	add hl,de			;69fe
	ex de,hl			;69ff
	ld hl,0e800h		;6a00   ; un sitio de paso
	ld bc,00010h		;6a03
	call ram_a_vram		;6a06   ; a la VRAM
	ret			;6a09
sitio_del_sprite:
	ld h,000h		;6a0a
	ld l,a			;6a0c
	add hl,hl			;6a0d   ; ocho bytes por numero
	add hl,hl			;6a0e
	add hl,hl			;6a0f
	ld de,01800h		;6a10   ; los dibujos de sprite
	add hl,de			;6a13
	ex de,hl			;6a14
	ret			;6a15

; ----------------------------------------------------------------------
; DATOS registros_del_vdp: Del 0 al 7: SCREEN 2, sprites de 16 x 16, nombres
;   en 0x3800, colores en 0x2000, sprites en 0x3B00 y 0x1800
;   0x6a16..0x6a1e  (8 bytes)
DATA_registros_del_vdp:
	defb 002h,082h,00eh,0ffh,003h,076h,003h,001h	; 6a16  .....v..

; ----------------------------------------------------------------------
; DATOS sprites_del_laser: Numero de sprite y del que va en espejo; 0,
;   ninguno. FF cierra
;   0x6a1e..0x6a41  (35 bytes)
DATA_sprites_del_laser:
	defb 000h,000h	; 6a1e
	defb 004h,07ch	; 6a20
	defb 008h,078h	; 6a22
	defb 00ch,074h	; 6a24
	defb 010h,070h	; 6a26
	defb 014h,06ch	; 6a28
	defb 018h,068h	; 6a2a
	defb 01ch,064h	; 6a2c
	defb 020h,060h	; 6a2e
	defb 024h,05ch	; 6a30
	defb 028h,058h	; 6a32
	defb 02ch,054h	; 6a34
	defb 030h,050h	; 6a36
	defb 034h,04ch	; 6a38
	defb 038h,048h	; 6a3a
	defb 03ch,044h	; 6a3c
	defb 040h,000h	; 6a3e
	defb 0ffh	; 6a40

; ======================================================================
; CODIGO 0x6a41..0x6d7f  (830 bytes)
; ======================================================================


monta_plano:		; Trozos de columna, columnas y lista de enemigos
	ld hl,0e800h		;6a41   ; aqui, los trozos
suelta_trozos:
	ld a,(de)			;6a44
	ld c,a			;6a45
	and 0f0h		;6a46
	cp 050h		;6a48   ; 5x: repetir
	jr z,suelta_repite		;6a4a
	ld (hl),c			;6a4c
	inc hl			;6a4d
	inc de			;6a4e
	jr suelta_trozos		;6a4f
suelta_repite:
	inc de			;6a51
	ld a,(de)			;6a52
	inc de			;6a53
	or a			;6a54
	jr z,monta_columnas		;6a55   ; cero veces: se acabo
	ld b,a			;6a57
	ld a,c			;6a58
	exx			;6a59
	ld c,a			;6a5a
	ld b,004h		;6a5b   ; cuatro letras por byte
suelta_reparte:
	ld a,c			;6a5d   ; los dos bits, cuatro veces
	rra			;6a5e
	rr e		;6a5f
	rra			;6a61
	rr e		;6a62
	djnz suelta_reparte		;6a64
	ld a,e			;6a66
	exx			;6a67
suelta_llena:
	ld (hl),a			;6a68
	inc hl			;6a69
	djnz suelta_llena		;6a6a
	jr suelta_trozos		;6a6c
monta_columnas:
	ld hl,0ce58h		;6a6e   ; el plano, vacio
	ld de,0ce59h		;6a71   ; el plano, un byte mas alla
	ld (hl),000h		;6a74
	ld bc,0149eh		;6a76
	ldir		;6a79
	ld de,(0f2e2h)		;6a7b   ; que trozo va en cada columna
	xor a			;6a7f
	ld (0f2e4h),a		;6a80   ; veces que falta repetir la columna: a cero
	exx			;6a83
	ld hl,0ce58h		;6a84   ; el plano del nivel, o un sitio de paso
	ld b,078h		;6a87   ; 120 bytes de ancho
monta_byte:
	push bc			;6a89
	ld b,004h		;6a8a   ; cuatro letras por byte
monta_letra:
	push bc			;6a8c
	ld a,b			;6a8d   ; en que letra del byte
	ld (0f2e1h),a		;6a8e   ; que letra del byte se monta
	exx			;6a91
	call suelta_columna		;6a92   ; las 44 letras de la columna, sueltas
	exx			;6a95
	push hl			;6a96
	ld de,0edd0h		;6a97   ; una columna suelta, 44 letras
	ld b,02ch		;6a9a
monta_fila:
	push bc			;6a9c
	ld a,(de)			;6a9d
	ld b,(hl)			;6a9e
	or b			;6a9f   ; se junta con las otras tres
	ld (hl),a			;6aa0
	inc de			;6aa1   ; la letra siguiente de la columna
	ld bc,00078h		;6aa2   ; una fila del plano
	add hl,bc			;6aa5
	pop bc			;6aa6
	djnz monta_fila		;6aa7
	pop hl			;6aa9
	pop bc			;6aaa
	djnz monta_letra		;6aab
	inc hl			;6aad   ; el byte siguiente
	pop bc			;6aae   ; tambien 120 veces
	djnz monta_byte		;6aaf
monta_enemigos:
	ld hl,00000h		;6ab1
	ld de,(0f2e6h)		;6ab4   ; donde esta la lista de enemigos
	ld a,(de)			;6ab8   ; cuantos son
	inc de			;6ab9
	ex af,af'			;6aba
	ld hl,0ef70h		;6abb   ; la lista de enemigos del nivel
	ld b,004h		;6abe   ; cuatro listas: una por cada byte de la ficha
monta_lista:
	push bc			;6ac0
	push hl			;6ac1
	ex af,af'			;6ac2
	ld b,a			;6ac3
	ex af,af'			;6ac4
monta_dato:
	push bc			;6ac5
	ld a,(de)			;6ac6
	inc de			;6ac7
	inc a			;6ac8   ; FF: repetir
	jr z,monta_repite		;6ac9
	dec a			;6acb
	ld (hl),a			;6acc
	ld bc,00004h		;6acd   ; cuatro bytes por enemigo
	add hl,bc			;6ad0
monta_dato_otro:
	pop bc			;6ad1
	djnz monta_dato		;6ad2
	pop hl			;6ad4
	pop bc			;6ad5
	inc hl			;6ad6   ; la lista siguiente empieza un byte mas alla
	djnz monta_lista		;6ad7
	jr ajusta_enemigos		;6ad9
monta_repite:
	ld a,(de)			;6adb
	ld (0f2a9h),a		;6adc   ; un sitio de paso
	inc de			;6adf
	ex de,hl			;6ae0
	pop bc			;6ae1
	ld a,b			;6ae2
	sub (hl)			;6ae3   ; cuantos quedan
	inc a			;6ae4
	ld b,a			;6ae5
	push bc			;6ae6
	ex de,hl			;6ae7
	ld a,(de)			;6ae8
	ld b,a			;6ae9
	inc de			;6aea
	ld a,(0f2a9h)		;6aeb   ; un sitio de paso
monta_repite_uno:
	push bc			;6aee
	ld (hl),a			;6aef   ; el mismo valor
	ld bc,00004h		;6af0   ; en el enemigo siguiente
	add hl,bc			;6af3
	pop bc			;6af4
	djnz monta_repite_uno		;6af5
	jr monta_dato_otro		;6af7
ajusta_enemigos:
	ld ix,0ef70h		;6af9   ; la lista de enemigos del nivel
	ex af,af'			;6afd
	ld b,a			;6afe
ajusta_uno:
	ld a,(ix+003h)		;6aff   ; sus golpes en la lista
	and 00fh		;6b02
	cp 00fh		;6b04   ; 15 golpes...
	jr nz,ajusta_columna		;6b06
	ld (ix+003h),063h		;6b08   ; ...son 99
	set 6,(ix+000h)		;6b0c   ; y se marca
ajusta_columna:
	ld l,(ix+001h)		;6b10   ; su columna en la lista
	ld h,(ix+002h)		;6b13   ; su tipo en la lista
	srl h		;6b16   ; nueve bits de columna
	rr l		;6b18
	ld (ix+001h),l		;6b1a   ; su columna en la lista
	ld (ix+002h),h		;6b1d   ; su tipo en la lista
	ld hl,(0f2eeh)		;6b20   ; no es la primera vuelta?
	ld a,l			;6b23
	or h			;6b24
	jr z,ajusta_otro		;6b25
	ld a,(ix+003h)		;6b27   ; todos aguantan 15
	or 00fh		;6b2a
	ld (ix+003h),a		;6b2c   ; sus golpes en la lista
ajusta_otro:
	ld de,00004h		;6b2f
	add ix,de		;6b32
	djnz ajusta_uno		;6b34
	ld (ix+000h),0ffh		;6b36   ; FF: el final
	ret			;6b3a
suelta_columna:		; Las 44 letras de la columna siguiente
	ld a,(0f2e4h)		;6b3b   ; repitiendo?
	or a			;6b3e
	jr z,columna_nueva		;6b3f
	dec a			;6b41
	ld (0f2e4h),a		;6b42   ; veces que falta repetir la columna
	ld a,(0f2e5h)		;6b45   ; el mismo trozo
	dec de			;6b48
	jr columna_busca		;6b49
columna_nueva:
	ld a,(de)			;6b4b
	inc a			;6b4c   ; FF: repetir
	jr nz,columna_busca		;6b4d
	inc de			;6b4f
	ld a,(de)			;6b50
	inc a			;6b51
	ld (0f2e5h),a		;6b52   ; el trozo que se repite
	ld b,a			;6b55
	inc de			;6b56
	ld a,(de)			;6b57
	dec a			;6b58
	ld (0f2e4h),a		;6b59   ; cuantas quedan
	ld a,b			;6b5c
columna_busca:
	push de			;6b5d
	ld b,a			;6b5e
	ld de,0000bh		;6b5f   ; 11 bytes por trozo
	ld hl,0e7f5h		;6b62   ; un trozo antes del primero
columna_multiplica:
	add hl,de			;6b65
	djnz columna_multiplica		;6b66
	ld de,0edd0h		;6b68   ; una columna suelta, 44 letras
	ld b,00bh		;6b6b
columna_byte:
	push bc			;6b6d
	ld a,(hl)			;6b6e
	ld b,006h		;6b6f   ; la primera letra
columna_letra_1:
	srl a		;6b71
	djnz columna_letra_1		;6b73
	ld (de),a			;6b75
	inc de			;6b76
	ld a,(hl)			;6b77
	and 030h		;6b78   ; la segunda
	ld b,004h		;6b7a
columna_letra_2:
	srl a		;6b7c
	djnz columna_letra_2		;6b7e
	ld (de),a			;6b80
	inc de			;6b81
	ld a,(hl)			;6b82
	and 00ch		;6b83   ; la tercera
	srl a		;6b85
	srl a		;6b87
	ld (de),a			;6b89
	inc de			;6b8a
	ld a,(hl)			;6b8b
	and 003h		;6b8c   ; la cuarta
	ld (de),a			;6b8e
	inc de			;6b8f
	pop bc			;6b90
	inc hl			;6b91
	djnz columna_byte		;6b92
	ld hl,0edd0h		;6b94   ; y ahora, a su sitio dentro del byte del plano
	ld b,02ch		;6b97
columna_coloca:
	push bc			;6b99
	ld a,(0f2e1h)		;6b9a   ; que letra del byte se monta
	ld b,a			;6b9d
	dec b			;6b9e
	jr z,columna_otra		;6b9f
columna_corre:
	sla (hl)		;6ba1
	sla (hl)		;6ba3
	djnz columna_corre		;6ba5
columna_otra:
	inc hl			;6ba7   ; la letra siguiente
	pop bc			;6ba8
	djnz columna_coloca		;6ba9
	pop de			;6bab
	inc de			;6bac   ; el trozo siguiente
	ret			;6bad
carga_enemigos:		; Los dibujos de los tipos que diga la lista DE
	exx			;6bae
	ld hl,079e4h		;6baf   ; todos, sueltos de su compresion
	ld de,0c000h		;6bb2   ; la RAM de los dibujos
	call suelta		;6bb5   ; sin comprimir
	ld de,0ca60h		;6bb8   ; el tipo 2A es una letra de la pared del nivel, cuatro veces
	ld a,004h		;6bbb
pared_dibujo:
	ld hl,0f2f0h		;6bbd   ; el dibujo de la pared
	ld bc,00008h		;6bc0
	ldir		;6bc3
	dec a			;6bc5
	jr nz,pared_dibujo		;6bc6
	ld de,0d4e0h		;6bc8   ; y sus colores
	ld a,004h		;6bcb
pared_color:
	ld hl,0f2f8h		;6bcd   ; el color de la pared
	ld bc,00008h		;6bd0
	ldir		;6bd3
	dec a			;6bd5
	jr nz,pared_color		;6bd6
	exx			;6bd8
	ld a,060h		;6bd9   ; desde la letra 60
	ex af,af'			;6bdb
carga_tipo:
	ld a,(de)			;6bdc
	inc a			;6bdd
	ret z			;6bde   ; FF: el final
	dec a			;6bdf
	jr nz,carga_tipo_ya		;6be0
	ex af,af'			;6be2
	ld a,010h		;6be3   ; el tipo 0, siempre en la 10
	ex af,af'			;6be5
carga_tipo_ya:
	inc de			;6be6
	push de			;6be7
	ld d,000h		;6be8
	ld e,a			;6bea
	ld hl,0eea0h		;6beb   ; en que letra empieza cada tipo
	add hl,de			;6bee
	ex af,af'			;6bef
	ld (hl),a			;6bf0
	ex af,af'			;6bf1
	ld b,a			;6bf2
	add a,a			;6bf3   ; tres bytes por tipo
	add a,b			;6bf4
	ld e,a			;6bf5
	ld hl,0745eh		;6bf6   ; cuantos dibujos tiene y donde
	add hl,de			;6bf9
	ld a,(hl)			;6bfa
	inc hl			;6bfb
	ld b,(hl)			;6bfc
	inc hl			;6bfd
	ld h,(hl)			;6bfe
	ld l,b			;6bff
carga_dibujo:
	push af			;6c00
	and 003h		;6c01   ; dos bits por dibujo; 0, no hay mas
	or a			;6c03
	jr z,carga_tipo_otro		;6c04
	push hl			;6c06
	dec a			;6c07   ; 1: tal cual
	call z,sube_dibujo		;6c08
	dec a			;6c0b   ; 2: tal cual y en espejo
	call z,carga_y_espejo		;6c0c
	dec a			;6c0f   ; 3: tal cual y cabeza abajo
	call z,carga_y_cabeza_abajo		;6c10
	pop hl			;6c13
	ld de,00020h		;6c14   ; cuatro letras por dibujo
	add hl,de			;6c17
	pop af			;6c18
	srl a		;6c19
	srl a		;6c1b
	jr carga_dibujo		;6c1d
carga_tipo_otro:
	pop af			;6c1f
	pop de			;6c20
	jr carga_tipo		;6c21
carga_y_espejo:
	call sube_dibujo		;6c23
	push hl			;6c26
	pop ix		;6c27
	ld iy,0e800h		;6c29   ; un sitio de paso
	ld a,002h		;6c2d   ; las dos mitades
espejo_mitad:
	ld b,008h		;6c2f
espejo_par:
	ld h,(ix+000h)		;6c31
	ld l,(ix+008h)		;6c34
	ld c,010h		;6c37   ; dieciseis puntos
espejo_punto:
	srl h		;6c39
	rr l		;6c3b
	rl (iy+008h)		;6c3d   ; de la derecha de uno a la derecha del otro: queda al reves
	rl (iy+000h)		;6c41
	dec c			;6c45
	jr nz,espejo_punto		;6c46   ; los dieciseis
	inc ix		;6c48
	inc iy		;6c4a
	djnz espejo_par		;6c4c
	ld bc,00008h		;6c4e
	add ix,bc		;6c51   ; las otras dos letras
	add iy,bc		;6c53
	dec a			;6c55
	jr nz,espejo_mitad		;6c56
	ld de,00a60h		;6c58   ; sus colores
	add ix,de		;6c5b
	ld c,002h		;6c5d
espejo_colores:
	ld b,008h		;6c5f
espejo_color:
	ld a,(ix+000h)		;6c61
	ld (iy+008h),a		;6c64   ; cambia una letra por la otra
	ld a,(ix+008h)		;6c67
	ld (iy+000h),a		;6c6a
	inc ix		;6c6d
	inc iy		;6c6f
	djnz espejo_color		;6c71
	ld de,00008h		;6c73
	add ix,de		;6c76
	add iy,de		;6c78
	dec c			;6c7a
	jr nz,espejo_colores		;6c7b
	ld hl,0e800h		;6c7d   ; un sitio de paso
sube_dibujo_hecho:
	ld bc,00020h		;6c80
	jr sube_dibujo_a		;6c83
sube_dibujo:
	ld bc,00a80h		;6c85   ; los colores estan 2688 bytes mas alla
sube_dibujo_a:
	ld (0f2dfh),bc		;6c88   ; lo que hay entre dibujo y color
	ld bc,00020h		;6c8c   ; cuatro letras
	ld (0f2a9h),bc		;6c8f   ; un sitio de paso
	push hl			;6c93
	ex af,af'			;6c94
	ld l,a			;6c95
	ld h,000h		;6c96
	add hl,hl			;6c98   ; ocho bytes por letra
	add hl,hl			;6c99
	add hl,hl			;6c9a
	ex de,hl			;6c9b
	add a,004h		;6c9c   ; las cuatro siguientes
	ex af,af'			;6c9e
	pop hl			;6c9f
sube_tres_tercios:
	push hl			;6ca0
	push de			;6ca1
	ld b,003h		;6ca2   ; el dibujo, en los tres tercios
sube_un_tercio:
	push bc			;6ca4
	push hl			;6ca5
	push de			;6ca6
	ld bc,(0f2a9h)		;6ca7   ; un sitio de paso
	call ram_a_vram		;6cab   ; a la VRAM
	pop de			;6cae
	ld hl,00800h		;6caf
	add hl,de			;6cb2
	ex de,hl			;6cb3
	pop hl			;6cb4
	pop bc			;6cb5
	djnz sube_un_tercio		;6cb6
	pop de			;6cb8
	pop hl			;6cb9
	push hl			;6cba
	ex de,hl			;6cbb
	ld bc,02000h		;6cbc   ; y el color
	add hl,bc			;6cbf
	ex de,hl			;6cc0
	ld bc,(0f2dfh)		;6cc1   ; lo que hay entre dibujo y color
	add hl,bc			;6cc5
	ld b,003h		;6cc6
sube_color_tercio:
	push bc			;6cc8
	push hl			;6cc9
	push de			;6cca
	ld bc,(0f2a9h)		;6ccb   ; un sitio de paso
	call ram_a_vram		;6ccf   ; a la VRAM
	pop de			;6cd2
	ld hl,00800h		;6cd3
	add hl,de			;6cd6
	ex de,hl			;6cd7
	pop hl			;6cd8
	pop bc			;6cd9
	djnz sube_color_tercio		;6cda
	pop hl			;6cdc
	ret			;6cdd
carga_y_cabeza_abajo:
	call sube_dibujo		;6cde
	push hl			;6ce1
	pop ix		;6ce2
	ld iy,0e800h		;6ce4   ; un sitio de paso
	call cabeza_abajo		;6ce8
	ld iy,0e820h		;6ceb   ; lo mismo con los colores
	ld de,00a80h		;6cef
	add hl,de			;6cf2
	push hl			;6cf3
	pop ix		;6cf4
	call cabeza_abajo		;6cf6
	ld hl,0e800h		;6cf9   ; un sitio de paso
	jr sube_dibujo_hecho		;6cfc
cabeza_abajo:
	ld b,008h		;6cfe
cabeza_abajo_linea:
	ld a,(ix+000h)		;6d00
	ld (iy+017h),a		;6d03   ; la mitad de arriba, abajo
	ld a,(ix+008h)		;6d06
	ld (iy+01fh),a		;6d09
	ld a,(ix+010h)		;6d0c
	ld (iy+007h),a		;6d0f   ; y la de abajo, arriba
	ld a,(ix+018h)		;6d12
	ld (iy+00fh),a		;6d15
	inc ix		;6d18
	dec iy		;6d1a
	djnz cabeza_abajo_linea		;6d1c
	ret			;6d1e
carga_suelos:		; Las tres letras del nivel: 1, el suelo que hace daño; 2 y 3, pared
	ld hl,08c70h		;6d1f
	ld de,0ce58h		;6d22   ; el plano del nivel, o un sitio de paso
	call suelta		;6d25   ; sin comprimir
	ld bc,000f0h		;6d28   ; los colores, 240 bytes mas alla
	ld (0f2dfh),bc		;6d2b   ; lo que hay entre dibujo y color
	ld bc,00018h		;6d2f   ; tres letras
	ld (0f2a9h),bc		;6d32   ; un sitio de paso
	ld a,(0f2d8h)		;6d36   ; el nivel, de 0 a 9
	ld b,a			;6d39   ; 24 bytes por nivel
	add a,a			;6d3a
	add a,b			;6d3b
	ld l,a			;6d3c
	ld h,000h		;6d3d
	add hl,hl			;6d3f
	add hl,hl			;6d40
	add hl,hl			;6d41
	ld de,0ce58h		;6d42   ; el plano del nivel, o un sitio de paso
	add hl,de			;6d45
	push hl			;6d46
	ld de,00008h		;6d47   ; letra 1
	call sube_tres_tercios		;6d4a   ; en los tres tercios
	pop hl			;6d4d
	ld bc,00010h		;6d4e   ; la letra 3, la pared
	add hl,bc			;6d51
	ld de,0f2f0h		;6d52   ; se guarda para los trozos de pared que se rompen
	ld bc,00008h		;6d55
	ldir		;6d58
	ld bc,000e8h		;6d5a   ; y su color
	add hl,bc			;6d5d
	ld bc,00008h		;6d5e
	ldir		;6d61
	ret			;6d63
suelta_con_55:		; Lo mismo, con 55 de marca
	ld c,055h		;6d64
	jr suelta_mira		;6d66
suelta:		; Descomprime de HL a DE: bytes tal cual, o FF, valor y cuantos. Dos FF, final
	ld c,0ffh		;6d68
suelta_mira:
	ld a,(hl)			;6d6a
	cp c			;6d6b
	jr z,suelta_marca		;6d6c
	ld (de),a			;6d6e
	inc de			;6d6f
suelta_otro:
	inc hl			;6d70
	jr suelta_mira		;6d71
suelta_marca:
	inc hl			;6d73
	ld a,(hl)			;6d74
	cp c			;6d75   ; dos marcas seguidas: el final
	ret z			;6d76
	inc hl			;6d77
	ld b,(hl)			;6d78
suelta_repetido:
	ld (de),a			;6d79
	inc de			;6d7a
	djnz suelta_repetido		;6d7b
	jr suelta_otro		;6d7d

; ----------------------------------------------------------------------
; DATOS dibujos_de_thexder: Comprimidos: 2448 bytes
;   0x6d7f..0x73e4  (1637 bytes)
DATA_dibujos_de_thexder:
	defb 0ffh,000h,006h,070h,0fch,0ffh,000h,007h,015h,0ffh,000h,007h,0c0h,001h,007h,00fh	; 6d7f  ...p............
	defb 06fh,073h,003h,005h,001h,01bh,00dh,0f9h,000h,0c0h,0e0h,0dfh,0bfh,0f0h,008h,0fch	; 6d8f  os..............
	defb 070h,000h,000h,0e0h,0c0h,0ffh,000h,01eh,090h,060h,0ffh,000h,007h,0f0h,0ffh,000h	; 6d9f  p........`......
	defb 007h,070h,0f9h,0f6h,0e6h,070h,050h,0e0h,0e0h,0f0h,00fh,00fh,0e8h,007h,050h,0e0h	; 6daf  .p...pP.......P.
	defb 0e0h,0f0h,040h,040h,0efh,050h,000h,000h,080h,060h,0ffh,000h,01bh,002h,006h,00ch	; 6dbf  ..@@.P...`......
	defb 018h,002h,001h,003h,006h,02eh,074h,0f4h,0f4h,0e8h,0ffh,000h,007h,030h,065h,0cbh	; 6dcf  ......t......0e.
	defb 096h,00ch,021h,073h,0f4h,0eeh,094h,036h,076h,0edh,0c1h,0bah,016h,00eh,070h,0e0h	; 6ddf  ..!s...6v.....p.
	defb 0c0h,0c0h,080h,080h,000h,000h,06fh,036h,012h,0ffh,000h,005h,00ch,0ffh,000h,012h	; 6def  ......o6........
	defb 080h,080h,0ffh,0f0h,007h,070h,050h,040h,040h,0ffh,000h,007h,080h,0ffh,0f0h,005h	; 6dff  .....pP@@.......
	defb 0ffh,080h,003h,0ffh,0f0h,005h,0e0h,0f0h,0e0h,080h,080h,0ffh,0f0h,004h,000h,000h	; 6e0f  ................
	defb 0ffh,080h,003h,0ffh,000h,005h,0e0h,0ffh,000h,014h,004h,00ch,00ch,008h,01ch,01ch	; 6e1f  ................
	defb 03eh,022h,01ch,03eh,03eh,0ffh,000h,005h,010h,018h,018h,0ffh,00dh,005h,008h,004h	; 6e2f  >".>>...........
	defb 00ch,01ch,022h,09ch,000h,0f7h,0f7h,0ebh,0ddh,058h,058h,0ffh,0d8h,003h,088h,090h	; 6e3f  .."......XX.....
	defb 098h,00ch,004h,000h,000h,002h,002h,000h,000h,0ddh,0ddh,080h,05dh,0ddh,0c9h,041h	; 6e4f  ............]..A
	defb 000h,098h,090h,080h,000h,0a0h,0a0h,0ffh,000h,007h,0ffh,080h,003h,0ffh,0f0h,005h	; 6e5f  ................
	defb 070h,050h,040h,0ffh,000h,005h,0ffh,080h,003h,0ffh,0e0h,008h,040h,0f0h,0e0h,000h	; 6e6f  pP@.........@...
	defb 0f0h,0f0h,0e0h,0e0h,0ffh,0f0h,003h,0ffh,0e0h,003h,0f0h,0f0h,0e0h,0e0h,000h,000h	; 6e7f  ................
	defb 080h,080h,000h,000h,0ffh,0e0h,003h,0ffh,080h,004h,000h,0ffh,0f0h,003h,000h,080h	; 6e8f  ................
	defb 080h,000h,000h,003h,003h,01dh,01eh,01eh,003h,001h,002h,0c0h,0e0h,08eh,053h,0e9h	; 6e9f  ..............S.
	defb 0b4h,0dah,0edh,0ffh,000h,004h,080h,0c0h,020h,010h,017h,03ah,011h,006h,007h,003h	; 6eaf  ........ ..:....
	defb 001h,000h,072h,036h,0d6h,0f3h,019h,080h,0c0h,060h,060h,0f0h,0f8h,030h,088h,07ch	; 6ebf  ..r6.....``..0.|
	defb 00eh,003h,0ffh,000h,018h,0ffh,080h,005h,0ffh,0e0h,003h,0ffh,080h,003h,0e0h,0e0h	; 6ecf  ................
	defb 0ffh,0f0h,003h,0ffh,000h,004h,0ffh,0f0h,004h,0ffh,0e0h,003h,0ffh,0f0h,004h,000h	; 6edf  ................
	defb 0ffh,0f0h,006h,080h,080h,070h,050h,040h,050h,0ffh,0f0h,004h,0ffh,000h,027h,007h	; 6eef  .....pP@P.....'.
	defb 0ffh,000h,007h,070h,00dh,03eh,070h,02fh,007h,007h,003h,07ch,0f2h,0fbh,060h,0e6h	; 6eff  ...p.>p/...|..`.
	defb 059h,0c0h,0cfh,09fh,0f8h,038h,080h,07ch,01eh,003h,080h,0c0h,01eh,01fh,01fh,0e0h	; 6f0f  Y....8.|........
	defb 020h,0ffh,000h,003h,007h,0e0h,0f0h,0ffh,000h,01ch,0f0h,0ffh,000h,007h,070h,0f0h	; 6f1f   .............p.
	defb 0e0h,060h,060h,0ffh,0e0h,004h,0f0h,0f0h,0e0h,040h,040h,0ffh,0f0h,003h,040h,040h	; 6f2f  .``......@@...@@
	defb 0f0h,0f0h,0e0h,0e0h,080h,080h,0e9h,0e6h,0f6h,080h,080h,0ffh,000h,003h,0f0h,0e0h	; 6f3f  ................
	defb 0f0h,0ffh,000h,017h,03eh,00dh,006h,030h,073h,01ch,0ffh,000h,005h,080h,0c0h,0c0h	; 6f4f  ....>..0s.......
	defb 0ffh,000h,008h,0c7h,0b1h,070h,070h,026h,01fh,03fh,007h,000h,0e0h,070h,018h,000h	; 6f5f  .....pp&.?...p..
	defb 080h,0b0h,030h,0ffh,000h,003h,00eh,007h,003h,007h,00eh,0e0h,047h,003h,0f0h,0fch	; 6f6f  ..0.........G...
	defb 003h,03fh,0f0h,000h,080h,0c0h,080h,000h,0c0h,0ffh,000h,024h,0ffh,0f0h,006h,0ffh	; 6f7f  .?.........$....
	defb 000h,005h,070h,040h,040h,0ffh,000h,008h,0ffh,0e0h,008h,000h,0f0h,0e0h,0e0h,000h	; 6f8f  ..p@@...........
	defb 0ffh,080h,003h,0ffh,000h,003h,090h,0ffh,060h,003h,080h,0ffh,0e0h,005h,0feh,0feh	; 6f9f  ........`.......
	defb 0f0h,000h,0f0h,0f0h,0e0h,000h,0f0h,0ffh,000h,023h,07ch,01eh,028h,076h,002h,078h	; 6faf  .........#|.(v.x
	defb 04ch,0ffh,000h,00bh,001h,003h,003h,001h,000h,072h,0f2h,066h,08eh,0c4h,0e1h,090h	; 6fbf  L........r.f....
	defb 03bh,060h,060h,0a0h,0c0h,080h,0ffh,000h,009h,002h,00fh,023h,00fh,062h,0f0h,0f0h	; 6fcf  ;``........#.b..
	defb 0e0h,060h,000h,0a0h,020h,070h,0ffh,0f0h,005h,01fh,03eh,03eh,07ch,078h,0b8h,0c0h	; 6fdf  .`.. p....>>|x..
	defb 03ch,0c0h,0ffh,000h,007h,0f0h,0c0h,038h,0bch,0ffh,000h,00dh,0f0h,0f0h,070h,080h	; 6fef  <......8......p.
	defb 0ffh,0f0h,003h,0ffh,000h,00bh,0ffh,0e0h,004h,000h,0ffh,0f0h,003h,0ffh,0e0h,004h	; 6fff  ................
	defb 0ffh,080h,004h,050h,050h,0ffh,000h,009h,040h,040h,0ffh,0e0h,003h,070h,050h,050h	; 700f  ...PP...@@...pPP
	defb 040h,000h,0ffh,0e0h,008h,0ffh,040h,006h,080h,080h,040h,0ffh,000h,007h,0e0h,0f0h	; 701f  @.....@...@.....
	defb 080h,080h,0ffh,000h,00dh,07ch,01eh,028h,076h,002h,078h,04ch,0ffh,000h,00ch,001h	; 702f  .....|.(v.xL....
	defb 0ffh,000h,003h,032h,07ah,096h,065h,0f9h,0f8h,037h,086h,000h,000h,0ffh,060h,003h	; 703f  ...2z.e..7....`.
	defb 080h,000h,000h,001h,0ffh,000h,003h,003h,01fh,07fh,07fh,0c0h,00eh,08eh,0ceh,06ch	; 704f  ...............l
	defb 081h,0c7h,00fh,0ffh,000h,008h,0bch,090h,040h,060h,020h,0ffh,000h,003h,00eh,00eh	; 705f  ........@` .....
	defb 0ffh,01eh,003h,00eh,030h,017h,0ffh,000h,007h,080h,0ffh,000h,009h,0f0h,0f0h,070h	; 706f  ....0..........p
	defb 080h,0ffh,0f0h,003h,0ffh,000h,00ch,0e0h,0ffh,000h,003h,0ffh,0f0h,003h,0e0h,0e0h	; 707f  ................
	defb 0e8h,080h,080h,000h,000h,0ffh,080h,003h,040h,000h,000h,0e0h,0ffh,000h,003h,0ffh	; 708f  ........@.......
	defb 040h,004h,0ffh,0e0h,005h,070h,070h,0e0h,0ffh,000h,008h,040h,040h,0ffh,080h,003h	; 709f  @....pp....@@...
	defb 0ffh,000h,003h,0ffh,0e0h,006h,080h,080h,0ffh,000h,007h,080h,0ffh,000h,009h,07ch	; 70af  ...............|
	defb 01eh,028h,076h,002h,078h,04ch,0ffh,000h,00ch,001h,001h,000h,000h,032h,07ah,038h	; 70bf  .(v.xL.......2z8
	defb 0b7h,00fh,05fh,0c0h,0edh,0ffh,000h,003h,040h,0e0h,060h,0ffh,000h,00ah,00dh,01dh	; 70cf  .._.....@.`.....
	defb 01ch,01ch,012h,006h,03ch,03ch,080h,0c0h,0c0h,000h,060h,0c0h,0c0h,080h,0ffh,000h	; 70df  ....<<....`.....
	defb 008h,03dh,07dh,078h,078h,07ch,003h,0d0h,03eh,0ffh,000h,005h,0c0h,0ffh,000h,00bh	; 70ef  .=}xx|..>.......
	defb 0f0h,0f0h,070h,080h,0ffh,0f0h,003h,0ffh,000h,00ch,0e0h,0e0h,000h,000h,0ffh,0f0h	; 70ff  ..p.............
	defb 003h,0ffh,0e0h,005h,0ffh,000h,003h,0ffh,080h,003h,0ffh,000h,00ah,0ffh,0e0h,00bh	; 710f  ................
	defb 000h,0ffh,0e0h,004h,0ffh,000h,008h,0ffh,0e0h,005h,0ffh,080h,003h,0ffh,000h,005h	; 711f  ................
	defb 080h,0ffh,000h,00bh,07ch,01eh,028h,076h,002h,078h,044h,0ffh,000h,009h,001h,003h	; 712f  ....|.(v.xD.....
	defb 000h,003h,001h,000h,000h,039h,077h,037h,04fh,060h,074h,066h,0cfh,060h,0f0h,060h	; 713f  .....9w7O`tf.`.`
	defb 0ffh,000h,004h,0a0h,0ffh,000h,006h,003h,007h,033h,07bh,078h,0f0h,0f0h,060h,060h	; 714f  .........3{x..``
	defb 000h,0b0h,020h,070h,0ffh,0f0h,005h,01eh,03eh,03ch,078h,078h,0b8h,0c0h,03ch,0ffh	; 715f  .. p....><xx..<.
	defb 000h,008h,0f0h,0c0h,038h,0beh,0ffh,000h,00dh,0f0h,0f0h,070h,080h,0ffh,0f0h,003h	; 716f  ....8......p....
	defb 0ffh,000h,009h,050h,050h,000h,050h,050h,000h,000h,0ffh,0f0h,003h,0ffh,0e0h,005h	; 717f  ...PP.PP........
	defb 0ffh,080h,003h,0ffh,000h,004h,050h,0ffh,000h,006h,0e0h,0e0h,050h,050h,0ffh,0e0h	; 718f  ......P.....PP..
	defb 005h,000h,050h,050h,0ffh,040h,006h,0ffh,0e0h,006h,080h,080h,0ffh,000h,008h,040h	; 719f  ..PP.@.........@
	defb 050h,080h,080h,0ffh,000h,00dh,07ch,01eh,028h,076h,002h,078h,04ch,0ffh,000h,00ch	; 71af  P.....|.(v.xL...
	defb 001h,001h,000h,000h,032h,07ah,038h,0b7h,00fh,05fh,0c0h,0ech,0ffh,000h,003h,040h	; 71bf  ....2z8.._.....@
	defb 0e0h,060h,000h,000h,001h,0ffh,000h,003h,003h,01fh,07fh,07fh,0c0h,01ah,07ah,07ah	; 71cf  .`............zz
	defb 034h,081h,0e7h,00fh,0ffh,000h,008h,0bch,090h,040h,060h,020h,0ffh,000h,003h,00eh	; 71df  4........@` ....
	defb 00eh,0ffh,01eh,003h,00eh,030h,017h,0ffh,000h,007h,080h,0ffh,000h,009h,0f0h,0f0h	; 71ef  .....0..........
	defb 070h,080h,0ffh,0f0h,003h,0ffh,000h,00ch,0f0h,0f0h,000h,000h,0ffh,0f0h,003h,0ffh	; 71ff  p...............
	defb 0e0h,005h,0ffh,000h,003h,0ffh,080h,003h,000h,000h,0f0h,0ffh,000h,003h,0ffh,0e0h	; 720f  ................
	defb 004h,0f0h,0ffh,0e0h,006h,070h,0ffh,000h,008h,0e0h,0e0h,0ffh,080h,003h,0ffh,000h	; 721f  .....p..........
	defb 003h,050h,050h,0ffh,040h,004h,080h,080h,0ffh,000h,007h,080h,0ffh,000h,009h,07ch	; 722f  .PP.@..........|
	defb 01eh,028h,076h,002h,078h,04ch,0ffh,000h,00ch,001h,0ffh,000h,003h,032h,07ah,096h	; 723f  .(v.xL.......2z.
	defb 065h,0f9h,005h,077h,006h,000h,000h,0ffh,060h,003h,080h,0ffh,000h,00ah,008h,01fh	; 724f  e..w....`.......
	defb 02fh,022h,010h,001h,033h,027h,000h,000h,080h,060h,0e0h,0e0h,0c0h,0c0h,0ffh,000h	; 725f  /"..3'...`......
	defb 006h,001h,000h,06fh,06fh,04fh,057h,058h,007h,0e0h,07ch,080h,080h,0ffh,000h,003h	; 726f  ...ooOWX..|.....
	defb 0c0h,0ffh,000h,00bh,0f0h,0f0h,070h,080h,0ffh,0f0h,003h,0ffh,000h,00ch,0f0h,0ffh	; 727f  ......p.........
	defb 000h,003h,0ffh,0f0h,003h,0e0h,0e0h,00eh,080h,080h,000h,000h,0ffh,080h,003h,040h	; 728f  ...............@
	defb 0ffh,000h,00ah,0f0h,0ffh,0e0h,003h,0f0h,0ffh,0e0h,003h,000h,000h,0ffh,0e0h,006h	; 729f  ................
	defb 0ffh,000h,006h,080h,000h,0ffh,0e0h,005h,0ffh,080h,003h,0e0h,0e0h,0ffh,000h,003h	; 72af  ................
	defb 080h,0ffh,000h,007h,003h,000h,007h,000h,0fch,07ch,020h,0dch,08ch,0e2h,03ch,0ffh	; 72bf  .........| ...<.
	defb 000h,008h,00fh,01eh,024h,011h,038h,03ch,010h,00ch,041h,06dh,0ech,0edh,0c1h,01dh	; 72cf  ....$.8<..Am....
	defb 0b9h,0d0h,080h,080h,000h,080h,0c0h,080h,020h,060h,00dh,001h,003h,002h,000h,001h	; 72df  ........ `......
	defb 003h,003h,0c4h,0ceh,0deh,00ch,0c1h,0c3h,0c7h,0c7h,0ffh,000h,005h,0ffh,080h,003h	; 72ef  ................
	defb 003h,0ffh,007h,003h,00fh,000h,00fh,00bh,0ffh,0c7h,004h,086h,004h,081h,0c3h,0ffh	; 72ff  ................
	defb 080h,005h,000h,080h,0e0h,0ffh,000h,005h,0f0h,000h,0e0h,000h,0f0h,0f0h,070h,080h	; 730f  ..............p.
	defb 0ffh,0f0h,003h,0ffh,000h,008h,0ffh,0f0h,003h,0ffh,0e0h,004h,080h,0ffh,0f0h,003h	; 731f  ................
	defb 0e0h,0e0h,0ffh,050h,003h,0f0h,0f0h,000h,0ffh,0e0h,003h,0ffh,080h,003h,0ffh,0e0h	; 732f  ...P............
	defb 003h,000h,0ffh,0e0h,007h,0f0h,0ffh,0e0h,003h,0ffh,000h,005h,0ffh,0f0h,003h,0ffh	; 733f  ................
	defb 0e0h,005h,000h,080h,080h,0ffh,0e0h,006h,080h,080h,0ffh,0f0h,005h,000h,080h,080h	; 734f  ................
	defb 0ffh,000h,00bh,03eh,00fh,014h,03bh,001h,0ffh,000h,00bh,001h,001h,000h,001h,002h	; 735f  ...>..;.........
	defb 07ch,0e6h,09ah,03ch,01ch,04bh,0e7h,0e7h,0ffh,000h,004h,060h,0b0h,0b0h,0c0h,002h	; 736f  |..<.K.....`....
	defb 002h,0ffh,000h,006h,020h,078h,07ch,03dh,009h,003h,007h,01fh,0ffh,000h,003h,020h	; 737f  .... x|=....... 
	defb 0ffh,060h,004h,0ffh,000h,008h,01fh,0ffh,03eh,003h,01eh,060h,0cch,01eh,040h,080h	; 738f  .`......>..`..@.
	defb 080h,000h,080h,0c0h,040h,0ffh,000h,00ch,0f0h,0f0h,070h,080h,0f0h,0ffh,000h,00bh	; 739f  ....@.....p.....
	defb 0e0h,0e0h,000h,0e0h,0e0h,0ffh,0f0h,003h,0ffh,0e0h,005h,0ffh,000h,004h,0ffh,080h	; 73af  ................
	defb 003h,0ffh,0e0h,003h,0ffh,000h,006h,0ffh,0e0h,008h,0ffh,000h,003h,070h,050h,050h	; 73bf  .............pPP
	defb 040h,040h,0ffh,000h,008h,0ffh,0e0h,005h,0ffh,080h,003h,0ffh,040h,003h,000h,0ffh	; 73cf  @@..........@...
	defb 080h,003h,000h,0ffh,0ffh	; 73df

; ----------------------------------------------------------------------
; DATOS dibujo_avion_abajo: Comprimido: 72 de dibujo y 72 de color
;   0x73e4..0x745e  (122 bytes)
DATA_dibujo_avion_abajo:
	defb 000h,002h,002h,0ffh,000h,003h,004h,00ch,080h,0c9h,0ddh,0ddh,05dh,080h,0ddh,0ddh	; 73e4  ............]...
	defb 080h,0a0h,0a0h,080h,000h,080h,090h,098h,00ch,004h,008h,0ffh,00ch,003h,00dh,00dh	; 73f4  ................
	defb 0ddh,0ddh,0ebh,0f7h,0f7h,080h,022h,09ch,098h,090h,088h,0ffh,098h,003h,058h,0d8h	; 7404  ......".......X.
	defb 00dh,004h,0ffh,000h,006h,03eh,03eh,01ch,022h,03eh,01ch,01ch,008h,0d8h,010h,0ffh	; 7414  .....>>.">......
	defb 000h,007h,080h,080h,0ffh,000h,003h,0f0h,0f0h,0ffh,080h,005h,0ffh,0f0h,003h,0ffh	; 7424  ................
	defb 080h,004h,000h,0ffh,0e0h,004h,0ffh,0f0h,004h,0e0h,0e0h,080h,0ffh,0e0h,003h,0f0h	; 7434  ................
	defb 0f0h,0e0h,0f0h,040h,0ffh,0e0h,007h,0ffh,080h,003h,0ffh,000h,006h,040h,050h,070h	; 7444  ...@.........@Pp
	defb 0ffh,0f0h,005h,080h,080h,0ffh,000h,006h,0ffh,0ffh	; 7454  ..........

; ----------------------------------------------------------------------
; DATOS donde_estan_los_enemigos: Tres bytes por tipo: dos bits por dibujo (1
;   tal cual, 2 tambien en espejo, 3 tambien cabeza abajo) y su direccion ya
;   descomprimido
;   0x745e..0x74e8  (138 bytes)
DATA_donde_estan_los_enemigos:
	defb 0abh,000h,0c0h	; 745e
	defb 007h,080h,0c0h	; 7461
	defb 00fh,0c0h,0c0h	; 7464
	defb 00fh,000h,0c1h	; 7467
	defb 00ah,040h,0c1h	; 746a
	defb 00ah,080h,0c1h	; 746d
	defb 00ah,0c0h,0c1h	; 7470
	defb 006h,000h,0c2h	; 7473
	defb 006h,040h,0c2h	; 7476
	defb 002h,080h,0c2h	; 7479
	defb 005h,0a0h,0c2h	; 747c
	defb 005h,0e0h,0c2h	; 747f
	defb 005h,020h,0c3h	; 7482
	defb 005h,060h,0c3h	; 7485
	defb 005h,0a0h,0c3h	; 7488
	defb 005h,0e0h,0c3h	; 748b
	defb 005h,020h,0c4h	; 748e
	defb 005h,060h,0c4h	; 7491
	defb 005h,0a0h,0c4h	; 7494
	defb 005h,0e0h,0c4h	; 7497
	defb 005h,020h,0c5h	; 749a
	defb 005h,060h,0c5h	; 749d
	defb 005h,0a0h,0c5h	; 74a0
	defb 005h,0e0h,0c5h	; 74a3
	defb 005h,020h,0c6h	; 74a6
	defb 005h,060h,0c6h	; 74a9
	defb 005h,0a0h,0c6h	; 74ac
	defb 001h,0e0h,0c6h	; 74af
	defb 001h,000h,0c7h	; 74b2
	defb 001h,020h,0c7h	; 74b5
	defb 001h,040h,0c7h	; 74b8
	defb 001h,060h,0c7h	; 74bb
	defb 055h,080h,0c7h	; 74be
	defb 055h,000h,0c8h	; 74c1
	defb 015h,080h,0c8h	; 74c4
	defb 015h,0e0h,0c8h	; 74c7
	defb 001h,040h,0c9h	; 74ca
	defb 001h,060h,0c9h	; 74cd
	defb 001h,080h,0c9h	; 74d0
	defb 001h,000h,0cah	; 74d3
	defb 001h,020h,0cah	; 74d6
	defb 001h,040h,0cah	; 74d9
	defb 001h,060h,0cah	; 74dc
	defb 001h,0a0h,0c9h	; 74df
	defb 001h,0c0h,0c9h	; 74e2
	defb 001h,0e0h,0c9h	; 74e5

; ----------------------------------------------------------------------
; DATOS sprites: Comprimidos con 55 de marca: 800 bytes; dieciseis del laser
;   en ocho inclinaciones y otros para los estallidos y el escudo
;   0x74e8..0x7692  (426 bytes)
DATA_sprites:
	defb 055h,000h,009h,0ffh,055h,000h,00fh,0ffh,055h,000h,00dh,01fh,0e0h,055h,000h,00dh	; 74e8  U...U...U....U..
	defb 007h,0f8h,055h,000h,00fh,007h,0f8h,055h,000h,00dh,01fh,0e0h,055h,000h,00fh,003h	; 74f8  ..U....U....U...
	defb 01ch,0e0h,055h,000h,00bh,007h,038h,0c0h,055h,000h,00fh,001h,00eh,030h,0c0h,055h	; 7508  ..U...8.U....0.U
	defb 000h,009h,003h,00ch,070h,080h,055h,000h,00fh,001h,006h,018h,060h,080h,055h,000h	; 7518  ....p.U.....`.U.
	defb 007h,001h,006h,018h,060h,080h,055h,000h,00fh,001h,002h,00ch,010h,060h,080h,055h	; 7528  ....`.U......`.U
	defb 000h,005h,001h,006h,008h,030h,040h,080h,055h,000h,00fh,001h,002h,004h,008h,030h	; 7538  .....0@.U......0
	defb 040h,080h,055h,000h,003h,001h,002h,00ch,010h,020h,040h,080h,055h,000h,010h,001h	; 7548  @.U...... @.U...
	defb 002h,004h,008h,010h,020h,040h,080h,001h,002h,004h,008h,010h,020h,040h,080h,055h	; 7558  .... @...... @.U
	defb 000h,00fh,001h,001h,002h,004h,008h,010h,010h,020h,040h,004h,008h,010h,010h,020h	; 7568  ......... @.... 
	defb 040h,080h,055h,000h,010h,001h,001h,002h,004h,004h,008h,010h,010h,020h,008h,010h	; 7578  @.U.......... ..
	defb 010h,020h,040h,040h,080h,055h,000h,010h,001h,001h,002h,002h,004h,004h,008h,008h	; 7588  . @@.U..........
	defb 010h,010h,020h,020h,040h,040h,080h,080h,055h,000h,010h,001h,001h,055h,002h,003h	; 7598  ..  @@..U....U..
	defb 004h,004h,008h,008h,020h,020h,040h,040h,055h,080h,003h,055h,000h,00fh,055h,001h	; 75a8  ....  @@U..U..U.
	defb 004h,055h,002h,003h,055h,004h,003h,055h,040h,003h,055h,080h,003h,055h,000h,00fh	; 75b8  .U..U..U@.U..U..
	defb 055h,001h,006h,055h,002h,005h,055h,080h,005h,055h,000h,00eh,055h,001h,00ah,055h	; 75c8  U..U..U..U..U..U
	defb 002h,003h,055h,080h,003h,055h,000h,00dh,055h,001h,010h,055h,000h,016h,001h,003h	; 75d8  ..U..U..U..U....
	defb 003h,001h,055h,000h,00ch,080h,0c0h,0c0h,080h,055h,000h,00ah,001h,007h,007h,00fh	; 75e8  ..U......U......
	defb 00fh,007h,007h,001h,055h,000h,008h,080h,0e0h,0e0h,0f0h,0f0h,0e0h,0e0h,080h,055h	; 75f8  ....U..........U
	defb 000h,006h,003h,00fh,01fh,01fh,055h,03fh,004h,01fh,01fh,00fh,003h,055h,000h,004h	; 7608  ......U?.....U..
	defb 0c0h,0f0h,0f8h,0f8h,055h,0fch,004h,0f8h,0f8h,0f0h,0c0h,000h,000h,007h,01fh,03fh	; 7618  ....U..........?
	defb 07fh,07fh,055h,0ffh,006h,07fh,07fh,03fh,01fh,007h,0e0h,0f8h,0fch,0feh,0feh,055h	; 7628  ..U....?.......U
	defb 0ffh,006h,0feh,0feh,0fch,0f8h,0e0h,055h,000h,003h,003h,007h,00fh,01fh,01fh,03fh	; 7638  .......U.......?
	defb 03fh,055h,07fh,003h,055h,0ffh,003h,007h,03fh,055h,0ffh,00eh,0e0h,0fch,055h,0ffh	; 7648  ?U..U...?U....U.
	defb 00eh,055h,000h,003h,0c0h,0e0h,0f0h,0f8h,0f8h,0fch,0fch,055h,0feh,003h,055h,0ffh	; 7658  .U.........U..U.
	defb 006h,055h,07fh,003h,03fh,03fh,01fh,01fh,00fh,007h,003h,055h,000h,003h,055h,0ffh	; 7668  .U..??.....U..U.
	defb 00eh,03fh,007h,055h,0ffh,00eh,0fch,0e0h,055h,0ffh,003h,055h,0feh,003h,0fch,0fch	; 7678  .?.U....U..U....
	defb 0f8h,0f8h,0f0h,0e0h,0c0h,055h,000h,003h,055h,055h	; 7688  .....U..UU

; ----------------------------------------------------------------------
; DATOS letras: Comprimidas: 159 letras, con el logotipo dentro
;   0x7692..0x78b8  (550 bytes)
DATA_letras:
	defb 0ffh,000h,0ffh,0ffh,000h,082h,03ch,066h,066h,000h,0cch,0cch,078h,000h,004h,006h	; 7692  ......<ff...x...
	defb 006h,000h,00ch,00ch,008h,000h,03ch,006h,006h,038h,0c0h,0c0h,078h,000h,03ch,006h	; 76a2  ......<..8..x.<.
	defb 006h,038h,00ch,00ch,078h,000h,024h,066h,066h,038h,00ch,00ch,008h,000h,03ch,060h	; 76b2  .8..x.$ff8....<`
	defb 060h,038h,00ch,00ch,078h,000h,03ch,060h,060h,038h,0cch,0cch,078h,000h,03ch,006h	; 76c2  `8..x.<``8..x.<.
	defb 006h,000h,00ch,00ch,008h,000h,03ch,066h,066h,038h,0cch,0cch,078h,000h,03ch,066h	; 76d2  ......<ff8..x.<f
	defb 066h,038h,00ch,00ch,078h,0ffh,000h,003h,064h,068h,010h,02ch,04ch,000h,0ffh,001h	; 76e2  f8..x...dh.,L...
	defb 006h,0ffh,000h,01ah,0ffh,080h,006h,000h,000h,07ch,082h,0bah,0a2h,0bah,082h,07ch	; 76f2  .........|.....|
	defb 000h,010h,038h,038h,05ch,05ch,0eeh,0eeh,000h,0ech,0eeh,0ech,0e0h,0ech,0eeh,0ech	; 7702  ..88\\..........
	defb 000h,06ch,0eeh,0ffh,0e0h,003h,0eeh,06ch,000h,0ech,0ffh,0eeh,005h,0ech,000h,0feh	; 7712  .l.....l........
	defb 0feh,000h,0feh,0e0h,0feh,0feh,000h,0feh,0feh,000h,0feh,0ffh,0e0h,003h,000h,06ch	; 7722  ...............l
	defb 0eeh,0e0h,0eeh,0e6h,0eeh,06ch,000h,0ffh,0eeh,003h,0feh,0ffh,0eeh,003h,000h,0ffh	; 7732  .....l..........
	defb 038h,007h,000h,0ffh,00eh,004h,0eeh,0eeh,06ch,000h,0eeh,0ech,0e8h,0e0h,0e8h,0ech	; 7742  8.......l.......
	defb 0eeh,000h,0ffh,0e0h,004h,0e2h,0e6h,0eeh,000h,082h,0c6h,0ffh,0eeh,005h,000h,0c6h	; 7752  ................
	defb 0e6h,076h,0bah,0dch,0ceh,0c6h,000h,06ch,0ffh,0eeh,005h,06ch,000h,0ech,0eeh,0eeh	; 7762  .v.....l...l....
	defb 0ech,0ffh,0e0h,003h,0ffh,000h,006h,018h,018h,000h,0ech,0eeh,0ech,0e0h,0e8h,0ech	; 7772  ................
	defb 0eeh,000h,06eh,0e6h,072h,038h,09ch,0ceh,0ech,000h,0feh,0feh,000h,060h,060h,07eh	; 7782  ..n.r8.......``~
	defb 03eh,000h,0ffh,0eeh,006h,06ch,000h,0ffh,0eeh,003h,06ch,06ch,028h,028h,000h,0ffh	; 7792  >....l....ll((..
	defb 0eeh,005h,0c6h,082h,000h,0eeh,0eeh,074h,038h,05ch,0eeh,0eeh,000h,0ffh,0eeh,003h	; 77a2  .......t8\......
	defb 06ch,0ffh,038h,003h,000h,0f6h,0eeh,01ch,038h,070h,0eeh,0deh,0ffh,000h,023h,0fch	; 77b2  l.8.....8p....#.
	defb 0fch,0ffh,000h,004h,0ffh,07fh,007h,0ffh,000h,008h,0ffh,0fch,008h,0f8h,0feh,0ffh	; 77c2  ................
	defb 07fh,006h,000h,001h,087h,0cfh,0ffh,000h,004h,07ch,0ffh,0fch,007h,0ffh,003h,008h	; 77d2  .........|......
	defb 0ffh,03fh,008h,080h,0e0h,0f0h,0f8h,0f8h,0ffh,0fch,003h,080h,0e0h,0f0h,0f8h,0f8h	; 77e2  .?..............
	defb 0fch,0fch,0feh,0ffh,000h,005h,0ffh,07fh,003h,0ffh,003h,004h,0ffh,0f3h,004h,0ffh	; 77f2  ................
	defb 07fh,008h,0ffh,0fch,008h,0ffh,000h,00ch,0ffh,0fch,004h,03fh,00fh,007h,003h,003h	; 7802  ...........?....
	defb 0ffh,001h,003h,0ffh,000h,005h,0ffh,0feh,003h,0f0h,0c0h,080h,0ffh,000h,005h,0ffh	; 7812  ................
	defb 003h,008h,001h,0ffh,000h,003h,001h,003h,007h,00fh,0ffh,0feh,006h,0fch,0f8h,0ffh	; 7822  ................
	defb 0fch,008h,0ffh,07fh,003h,000h,000h,0bdh,081h,081h,0ffh,0f3h,004h,003h,0ffh,002h	; 7832  ................
	defb 003h,0ffh,0fch,005h,0f4h,004h,004h,0ffh,000h,008h,0ffh,0fch,004h,0ffh,000h,004h	; 7842  ................
	defb 0ffh,003h,005h,0ffh,002h,003h,0ffh,001h,003h,003h,003h,004h,008h,030h,0ffh,0feh	; 7852  .............0..
	defb 003h,000h,000h,001h,0ffh,000h,007h,080h,040h,030h,00fh,01fh,01fh,03fh,02fh,027h	; 7862  ........@0...?/'
	defb 020h,020h,0f0h,0f0h,0e0h,0e0h,0c0h,040h,040h,060h,0ffh,07fh,005h,03fh,01fh,007h	; 7872    .....@@`...?..
	defb 0ffh,000h,008h,0ffh,0fch,008h,0ffh,07fh,008h,0ffh,003h,008h,0ffh,0fch,008h,0ffh	; 7882  ................
	defb 07fh,006h,0feh,0f8h,0ffh,000h,004h,0cfh,087h,001h,000h,0ffh,0fch,008h,0ffh,03fh	; 7892  ...............?
	defb 008h,0ffh,0fch,003h,0f8h,0f8h,0f0h,0e0h,080h,0ffh,01fh,003h,00fh,00fh,007h,003h	; 78a2  ................
	defb 000h,0ffh,0feh,008h,0ffh,0ffh	; 78b2

; ----------------------------------------------------------------------
; DATOS colores_de_las_letras
;   0x78b8..0x79e4  (300 bytes)
DATA_colores_de_las_letras:
	defb 0ffh,000h,0ffh,0ffh,000h,081h,0ffh,090h,050h,0ffh,0f0h,010h,000h,00fh,0ffh,008h	; 78b8  ........P.......
	defb 004h,00fh,000h,000h,00fh,0ffh,002h,004h,00fh,000h,000h,00fh,0ffh,00bh,004h,00fh	; 78c8  ................
	defb 000h,0ffh,0f0h,0e0h,000h,00fh,0ffh,000h,004h,00fh,000h,000h,00fh,0ffh,000h,004h	; 78d8  ................
	defb 00fh,0ffh,000h,003h,0ffh,009h,004h,000h,000h,0ffh,090h,008h,0ffh,0f0h,008h,00fh	; 78e8  ................
	defb 0efh,0ffh,07fh,006h,00fh,00eh,0ffh,007h,006h,0f0h,0e0h,0ffh,070h,006h,0f0h,0e0h	; 78f8  ............p...
	defb 0ffh,07fh,006h,000h,0ffh,070h,003h,0ffh,007h,004h,0f0h,0e0h,0ffh,070h,006h,0f0h	; 7908  .....p.......p..
	defb 0e0h,0ffh,070h,006h,0f0h,0e0h,0ffh,070h,006h,0f0h,0e0h,0ffh,070h,006h,0f0h,0e0h	; 7918  ..p....p....p...
	defb 0ffh,070h,006h,0ffh,000h,004h,00fh,0ffh,07fh,003h,0ffh,070h,008h,0ffh,07fh,008h	; 7928  .p.........p....
	defb 0ffh,070h,008h,0ffh,000h,004h,00fh,0ffh,007h,003h,0ffh,000h,004h,0f0h,0ffh,070h	; 7938  .p.............p
	defb 00bh,0ffh,007h,005h,0ffh,070h,006h,0ffh,000h,005h,0ffh,070h,009h,0ffh,000h,003h	; 7948  .....p.....p....
	defb 0ffh,070h,014h,0ffh,07fh,003h,007h,005h,040h,050h,050h,0ffh,070h,004h,050h,040h	; 7958  .p......@PP.p.P@
	defb 050h,050h,0ffh,070h,004h,050h,040h,050h,050h,0ffh,007h,003h,004h,0ffh,000h,004h	; 7968  PP.p.P@PP.......
	defb 0ffh,070h,003h,040h,0ffh,000h,004h,0ffh,070h,004h,050h,040h,050h,050h,0ffh,070h	; 7978  .p.@....p.P@PP.p
	defb 004h,050h,040h,050h,050h,0ffh,070h,003h,007h,005h,004h,0ffh,000h,007h,040h,050h	; 7988  .P@PP.p.......@P
	defb 050h,0ffh,070h,005h,040h,050h,050h,0ffh,070h,005h,040h,050h,050h,05fh,04fh,04fh	; 7998  P.p.@PP.p.@PP_OO
	defb 0ffh,040h,005h,00fh,0ffh,004h,007h,0f0h,0ffh,040h,007h,05fh,0ffh,04fh,007h,050h	; 79a8  .@.......@._.O.P
	defb 0ffh,040h,007h,050h,0ffh,040h,007h,05fh,0ffh,04fh,005h,040h,040h,005h,0ffh,004h	; 79b8  .@.P.@._.O.@@...
	defb 003h,0ffh,040h,003h,000h,050h,0ffh,040h,007h,050h,0ffh,040h,007h,050h,0ffh,040h	; 79c8  ..@..P.@.P.@.P.@
	defb 007h,050h,0ffh,040h,006h,000h,050h,0ffh,040h,007h,0ffh,0ffh	; 79d8  .P.@..P.@...

; ----------------------------------------------------------------------
; DATOS dibujos_de_los_enemigos: Comprimidos: 2688 bytes de dibujo y 2688 de
;   color
;   0x79e4..0x8c70  (4748 bytes)
DATA_dibujos_de_los_enemigos:
	defb 000h,000h,001h,003h,003h,004h,007h,007h,000h,000h,0c0h,0a0h,0e0h,010h,0f0h,0f0h	; 79e4  ................
	defb 007h,007h,003h,004h,007h,007h,004h,000h,0f0h,0f0h,0e0h,010h,0f0h,0f0h,090h,0ffh	; 79f4  ................
	defb 000h,005h,001h,003h,007h,00fh,0ffh,000h,003h,070h,078h,068h,038h,080h,017h,037h	; 7a04  .........pxh8..7
	defb 073h,018h,01fh,022h,004h,000h,0f0h,0e0h,0c0h,080h,0ffh,000h,009h,07bh,037h,037h	; 7a14  s..".........{77
	defb 0ffh,000h,005h,0e0h,0d8h,0dch,077h,037h,037h,07bh,0ffh,000h,004h,0dch,0d4h,0d8h	; 7a24  ......w77{......
	defb 0e0h,0ffh,000h,005h,004h,026h,01fh,018h,073h,037h,017h,0ffh,000h,004h,080h,0c0h	; 7a34  .....&..s7......
	defb 0e0h,0f0h,00fh,007h,003h,001h,0ffh,000h,004h,080h,038h,058h,078h,070h,0ffh,000h	; 7a44  ..........8Xxp..
	defb 003h,007h,01fh,03fh,07ch,078h,0f8h,0fch,000h,0e0h,0f8h,0fch,03eh,01eh,01fh,03fh	; 7a54  ...?|x......>..?
	defb 0ffh,000h,004h,07fh,07fh,03fh,01fh,007h,0ffh,000h,003h,0feh,0feh,0fch,0f8h,0e0h	; 7a64  .....?..........
	defb 007h,01fh,03fh,07fh,07fh,0fch,0fch,0f8h,0e0h,0f8h,0fch,0feh,0feh,03fh,03fh,01fh	; 7a74  ..?..........??.
	defb 0f8h,0f8h,0fch,07ch,07fh,03fh,01fh,007h,01fh,01fh,03fh,03eh,0feh,0fch,0f8h,0e0h	; 7a84  ...|.?....?>....
	defb 0ffh,000h,005h,0f8h,0f9h,0fbh,0ffh,000h,005h,01fh,09fh,05fh,0fbh,0f9h,0f8h,0f8h	; 7a94  ..........._....
	defb 0ffh,000h,004h,0dfh,09fh,01fh,01fh,0ffh,000h,014h,0f9h,0f8h,0ffh,000h,006h,09fh	; 7aa4  ................
	defb 01fh,0ffh,000h,006h,0ffh,0f7h,005h,0f0h,0f3h,0f6h,080h,0ffh,0bch,004h,03ch,03ch	; 7ab4  ..............<<
	defb 0bch,0f7h,0f3h,0f0h,0f7h,0f7h,0f4h,0f7h,0f0h,0bch,03ch,03ch,0a4h,0a4h,0bch,080h	; 7ac4  ..........<<....
	defb 0ffh,000h,004h,0f0h,0f0h,0f7h,0f0h,0f3h,0ffh,000h,004h,03ch,0bch,03ch,03ch,0f7h	; 7ad4  ...........<.<<.
	defb 0f4h,0f4h,097h,090h,0f0h,000h,000h,0ffh,0a4h,003h,0bch,0ffh,000h,005h,003h,00ch	; 7ae4  ................
	defb 01eh,02eh,01ch,041h,0feh,0e0h,0f8h,000h,07eh,07fh,0f8h,0feh,0f9h,07fh,01eh,0ffh	; 7af4  ...A....~.......
	defb 000h,003h,003h,006h,01ch,01eh,0f6h,036h,036h,041h,08fh,03ch,0f0h,0ffh,000h,004h	; 7b04  .......66A.<....
	defb 003h,00ch,01eh,02eh,0ffh,000h,003h,0e0h,0f8h,000h,03eh,03fh,01ch,041h,0feh,07fh	; 7b14  ..........>?.A..
	defb 03ch,001h,008h,037h,0f8h,0feh,0f9h,0e6h,016h,031h,07fh,0e0h,00fh,030h,046h,0abh	; 7b24  <..7.....1...0F.
	defb 0abh,046h,030h,007h,0c0h,0e0h,070h,070h,078h,078h,0fch,0fch,083h,061h,018h,006h	; 7b34  .F0...ppxx...a..
	defb 001h,0ffh,000h,003h,0fch,01fh,01fh,01eh,082h,07ch,0ffh,000h,008h,00fh,030h,0ffh	; 7b44  .........|....0.
	defb 000h,006h,0c0h,0f0h,046h,0abh,0abh,046h,030h,07fh,038h,07fh,078h,078h,07ch,07eh	; 7b54  ....F..F0.8.xx|~
	defb 000h,000h,0e3h,0e3h,03ch,07eh,0f8h,0f9h,062h,03ch,003h,07fh,000h,07ch,07eh,07fh	; 7b64  ....<~..b<...|~.
	defb 0feh,000h,0fch,0f8h,050h,0a0h,040h,000h,000h,003h,003h,007h,0e0h,0f0h,060h,060h	; 7b74  ....P.@.......``
	defb 0c0h,000h,080h,080h,0ffh,000h,006h,03ch,07eh,0ffh,000h,009h,0fdh,072h,03ch,003h	; 7b84  .......<~....r<.
	defb 000h,000h,0e7h,078h,07ch,07fh,0feh,000h,0fch,0f8h,0f0h,003h,007h,01fh,03fh,07fh	; 7b94  ...x|.........?.
	defb 07ch,079h,03bh,080h,0c0h,0e0h,0e0h,0f0h,038h,098h,05ch,01bh,009h,00ch,007h,003h	; 7ba4  |y;.....8.\.....
	defb 003h,001h,000h,0deh,09eh,03fh,000h,0feh,0f8h,0f0h,0e0h,0ffh,001h,007h,005h,0ffh	; 7bb4  .....?..........
	defb 080h,007h,0a0h,005h,0ffh,001h,007h,0a0h,0ffh,080h,007h,0ffh,000h,003h,072h,0fbh	; 7bc4  ..............r.
	defb 0eah,0c8h,070h,070h,0f8h,0e8h,0c8h,070h,008h,01ch,000h,008h,01ch,000h,00eh,01fh	; 7bd4  ..pp...p........
	defb 01dh,019h,00eh,00eh,01fh,05dh,0d9h,04eh,0ffh,000h,004h,038h,07ch,075h,065h,038h	; 7be4  .....].N...8|ue8
	defb 000h,018h,000h,01ch,03eh,0bah,0b2h,01ch,000h,018h,018h,000h,038h,07dh,075h,064h	; 7bf4  ....>.......8}ud
	defb 038h,000h,018h,000h,01ch,0beh,0bah,032h,01ch,0ffh,000h,003h,0ffh,001h,003h,00fh	; 7c04  8......2........
	defb 000h,07fh,000h,000h,0c0h,080h,080h,0b0h,07ah,000h,03fh,07fh,001h,003h,0ffh,000h	; 7c14  ........z.?.....
	defb 005h,0feh,080h,0c0h,0ffh,000h,004h,020h,040h,0c3h,0c7h,0cfh,0cfh,0efh,0f7h,008h	; 7c24  ....... @.......
	defb 004h,086h,0c6h,0e6h,0e6h,0eeh,0deh,0e0h,0dfh,04bh,02bh,04bh,08bh,005h,003h,01ch	; 7c34  .........K+K....
	defb 0ech,0c8h,0d0h,0c8h,0c4h,080h,000h,000h,00ch,03bh,077h,06fh,0efh,0efh,0f7h,000h	; 7c44  .........;wo....
	defb 060h,0b8h,0dch,0ech,0eeh,0eeh,0deh,0e0h,0dfh,04bh,0ffh,02bh,003h,025h,003h,01ch	; 7c54  `........K.+.%..
	defb 0ech,0c8h,0ffh,0d0h,003h,090h,000h,000h,004h,00eh,005h,003h,009h,01ch,026h,000h	; 7c64  ..............&.
	defb 020h,070h,0a0h,0c0h,090h,038h,064h,0ffh,023h,004h,015h,012h,008h,008h,0ffh,0c4h	; 7c74   p...8d.#.......
	defb 004h,0a8h,048h,010h,010h,004h,00eh,025h,073h,059h,0c4h,083h,083h,020h,070h,0a4h	; 7c84  ..H....%sY... p.
	defb 0ceh,09bh,023h,0c1h,0c1h,083h,087h,08bh,0d5h,064h,040h,000h,000h,0c1h,0e1h,0d1h	; 7c94  ..#......d@.....
	defb 0abh,026h,002h,000h,000h,03eh,07eh,0ffh,0feh,003h,0fch,0fch,007h,0fch,0feh,0ffh	; 7ca4  .&...>~.........
	defb 000h,003h,03fh,03fh,01fh,0f8h,0f8h,0fch,0fch,000h,000h,07fh,03fh,0e0h,01fh,03fh	; 7cb4  ..??........?..?
	defb 03fh,07fh,07fh,07eh,07ch,000h,0c0h,0f0h,078h,07ch,03ch,01bh,007h,000h,003h,00fh	; 7cc4  ?..~|...x|<.....
	defb 01eh,03eh,03ch,0d8h,0e0h,007h,007h,01bh,03ch,07ch,07ch,0f8h,0ffh,0e0h,003h,0d8h	; 7cd4  .><.....<||.....
	defb 03ch,03eh,03eh,01fh,007h,000h,00dh,01dh,01dh,03dh,03dh,079h,079h,000h,060h,070h	; 7ce4  <>>......==yy.`p
	defb 070h,078h,078h,03ch,03ch,071h,000h,003h,007h,00fh,017h,037h,073h,01ch,000h,080h	; 7cf4  pxx<<q.....7s...
	defb 0c0h,0e0h,0d0h,0d8h,09ch,000h,0ffh,001h,007h,0ffh,000h,008h,00dh,01dh,01dh,03dh	; 7d04  ...............=
	defb 03bh,07bh,07bh,075h,060h,070h,070h,078h,0b8h,0bch,0bch,05ch,000h,020h,070h,0f8h	; 7d14  ;{{u`ppx...\. p.
	defb 070h,02bh,007h,00fh,000h,008h,01ch,03eh,01ch,0a8h,0c0h,0e0h,00fh,007h,02bh,070h	; 7d24  p+.....>......+p
	defb 0f8h,070h,020h,000h,0e0h,0c0h,0a8h,01ch,03eh,01ch,008h,0ffh,000h,004h,008h,01ch	; 7d34  .p .....>.......
	defb 03eh,01ch,001h,0ffh,000h,003h,020h,070h,0f8h,070h,0a0h,00bh,01dh,03eh,01ch,008h	; 7d44  >..... p.p...>..
	defb 0ffh,000h,003h,0c0h,030h,078h,070h,020h,0ffh,000h,003h,01fh,03fh,070h,060h,0e0h	; 7d54  ....0xp ....?p`.
	defb 0ffh,0c0h,003h,0e0h,0f8h,03eh,003h,070h,038h,01ch,00ch,0c0h,0e0h,060h,030h,038h	; 7d64  .....>.p8....`08
	defb 01fh,00fh,000h,006h,006h,00eh,00ch,01ch,0f8h,0e0h,0ffh,000h,003h,00fh,01fh,038h	; 7d74  ...............8
	defb 073h,067h,0ceh,000h,000h,0c0h,0f0h,038h,09ch,0cfh,0c0h,0ceh,066h,070h,039h,01fh	; 7d84  sg.....8....fp9.
	defb 006h,000h,000h,060h,060h,0c0h,0c0h,080h,0ffh,000h,006h,00ch,01bh,017h,00fh,00fh	; 7d94  ...``...........
	defb 000h,000h,060h,030h,090h,0c0h,0d8h,0bch,001h,00ch,00eh,006h,0ffh,000h,004h,0bch	; 7da4  ..`0............
	defb 0d0h,0e8h,0d8h,030h,060h,0ffh,000h,003h,070h,0f8h,0fch,07bh,017h,00fh,00fh,030h	; 7db4  ...0`...p..{...0
	defb 078h,078h,030h,0c6h,0efh,0dfh,0bfh,001h,00ch,03eh,07eh,07ch,07ch,038h,000h,0beh	; 7dc4  xx0......>~||8..
	defb 0c0h,0e8h,0dch,03ch,07ch,038h,000h,004h,00ch,01ch,03ch,07ch,0fch,002h,001h,020h	; 7dd4  ...<|8....<|... 
	defb 030h,038h,03ch,03eh,03fh,040h,080h,001h,002h,0fch,07ch,03ch,01ch,00ch,004h,080h	; 7de4  08<>?@....|<....
	defb 040h,03fh,03eh,03ch,038h,030h,020h,000h,000h,001h,003h,007h,00fh,01fh,03fh,000h	; 7df4  @?><80 .......?.
	defb 000h,080h,0c0h,0e0h,0f0h,0f8h,0fch,03fh,01fh,00fh,007h,003h,001h,000h,000h,0fch	; 7e04  .......?........
	defb 0f8h,0f0h,0e0h,0c0h,080h,0ffh,000h,005h,004h,00eh,01ah,038h,033h,0ffh,000h,003h	; 7e14  ...........83...
	defb 040h,0e0h,0b0h,038h,098h,0ffh,037h,003h,063h,0ffh,060h,004h,0ffh,0d8h,003h,08ch	; 7e24  @..8..7.c.`.....
	defb 0ffh,00ch,004h,0ffh,000h,005h,004h,00eh,01ah,0ffh,000h,005h,040h,0e0h,0b0h,030h	; 7e34  ............@..0
	defb 033h,0ffh,067h,003h,0c3h,0c0h,0c0h,018h,098h,0ffh,0cch,003h,086h,006h,006h,000h	; 7e44  3.g.............
	defb 000h,003h,007h,0ffh,00fh,003h,017h,000h,000h,080h,0c0h,0ffh,0e0h,003h,0d0h,038h	; 7e54  ...............8
	defb 065h,063h,067h,060h,0ffh,0c0h,003h,038h,04ch,08ch,0cch,00ch,0ffh,006h,003h,0ffh	; 7e64  ecg`...8L.......
	defb 000h,004h,003h,007h,00fh,00fh,0ffh,000h,004h,080h,0c0h,0e0h,0e0h,00fh,067h,0f8h	; 7e74  ..............g.
	defb 0ddh,0c3h,047h,060h,060h,0e0h,0cch,03eh,076h,086h,0c4h,00ch,00ch,000h,000h,00fh	; 7e84  ..G``..>v.......
	defb 03fh,0ffh,07fh,003h,03fh,000h,000h,0e0h,0f8h,0fch,0f4h,0f4h,0d8h,00fh,000h,007h	; 7e94  ?...?...........
	defb 023h,040h,060h,03fh,00fh,0e0h,000h,0c0h,088h,004h,00ch,0f8h,0e0h,00fh,03fh,0ffh	; 7ea4  #@`?..........?.
	defb 07fh,003h,03fh,00fh,000h,0e0h,0f0h,0fch,0f4h,0f4h,0d8h,0e0h,000h,003h,007h,007h	; 7eb4  ..?.............
	defb 023h,040h,060h,03fh,00fh,080h,0c0h,0c0h,088h,004h,00ch,0f8h,0e0h,000h,000h,00fh	; 7ec4  #@`?............
	defb 030h,060h,043h,0c7h,0c7h,000h,000h,0e0h,018h,00ch,084h,0c6h,0c6h,0c7h,043h,060h	; 7ed4  0`C...........C`
	defb 030h,00fh,0ffh,000h,003h,0c6h,084h,00ch,018h,0e0h,0ffh,000h,006h,00fh,030h,063h	; 7ee4  0.............0c
	defb 0c7h,0c7h,0ffh,000h,003h,0e0h,018h,08ch,0c6h,0c6h,0c7h,063h,030h,00fh,0ffh,000h	; 7ef4  ...........c0...
	defb 004h,0c6h,08ch,018h,0e0h,0ffh,000h,006h,003h,007h,070h,04fh,02fh,0ffh,000h,003h	; 7f04  ..........pO/...
	defb 080h,0c0h,0e2h,0e4h,0e8h,000h,057h,0dfh,000h,019h,0b3h,066h,04ch,01dh,0d4h,0fbh	; 7f14  ......W....fL...
	defb 000h,098h,032h,066h,0cdh,098h,000h,000h,003h,007h,0ffh,02fh,003h,0ffh,000h,003h	; 7f24  ..2f......./....
	defb 080h,0c0h,0ffh,0e8h,003h,000h,057h,0dfh,000h,0f9h,0b3h,066h,0cch,0ddh,0d4h,0fbh	; 7f34  ......W....f....
	defb 000h,099h,033h,066h,0cdh,09fh,000h,03ch,07ch,0ffh,0fch,003h,0f8h,003h,000h,078h	; 7f44  ..3f...<|......x
	defb 07ch,0ffh,07eh,003h,03eh,080h,007h,003h,0f8h,0ffh,0fch,003h,07ch,03ch,0c0h,080h	; 7f54  |.~.>.......|<..
	defb 03eh,0ffh,07eh,003h,07ch,078h,000h,00eh,01eh,03eh,07ch,07ch,0f8h,0e3h,000h,0e0h	; 7f64  >.~.|x...>||....
	defb 0f0h,0f8h,07ch,07ch,03eh,08eh,007h,0e3h,0f8h,07ch,07ch,03eh,01eh,006h,0c0h,08eh	; 7f74  ..||>....||>....
	defb 03eh,07ch,07ch,0f8h,0f0h,0c0h,00fh,047h,067h,0f3h,0f3h,0f9h,0f0h,003h,0f0h,0e2h	; 7f84  >||....Gg.......
	defb 0e6h,0cfh,0cfh,09fh,00fh,0c0h,003h,0f0h,0f9h,0f3h,0f3h,067h,047h,00fh,0c0h,00fh	; 7f94  ...........gG...
	defb 09fh,0cfh,0cfh,0e6h,0e2h,0f0h,000h,000h,00fh,017h,03bh,03bh,03dh,0ffh,000h,003h	; 7fa4  ..........;;=...
	defb 0f0h,0e8h,0d8h,0dch,0bch,000h,03dh,03bh,037h,017h,00fh,0ffh,000h,003h,0bch,0dch	; 7fb4  ......=;7.......
	defb 0ech,0e8h,0f0h,0ffh,000h,003h,03fh,0ffh,07fh,005h,000h,000h,0f8h,0ffh,0fch,005h	; 7fc4  ......?.........
	defb 0feh,0feh,079h,079h,0ffh,07fh,003h,007h,001h,07eh,09ch,09ch,0ffh,0fch,004h,0f8h	; 7fd4  ..yy.....~......
	defb 038h,01fh,0ffh,03fh,005h,07fh,07fh,0fch,0ffh,0feh,005h,000h,000h,03ch,03ch,0ffh	; 7fe4  8..?.........<<.
	defb 03fh,004h,01fh,00eh,0ceh,0ceh,0ffh,0feh,003h,0c0h,080h,07eh,000h,007h,02fh,037h	; 7ff4  ?..........~../7
	defb 077h,07bh,0fah,0fch,000h,0e0h,0f4h,0eeh,0eeh,0deh,05fh,03fh,03ch,00fh,01fh,03bh	; 8004  w{........_?<..;
	defb 037h,00fh,00fh,006h,03eh,0f0h,0f8h,0dch,0ech,0f0h,0f0h,060h,0ffh,000h,003h,007h	; 8014  7...>......`....
	defb 017h,03bh,0ffh,000h,005h,0e0h,0e8h,0deh,0dfh,000h,0f7h,070h,01fh,01fh,01bh,00dh	; 8024  .;.........p....
	defb 00bh,003h,0dfh,00eh,0f8h,0f8h,0d8h,0b0h,0d0h,0c0h,001h,005h,0ffh,00fh,003h,007h	; 8034  ................
	defb 003h,041h,080h,0a0h,0ffh,0f0h,003h,0e0h,0c0h,082h,071h,079h,03dh,03dh,01dh,00eh	; 8044  .A........qy==..
	defb 006h,003h,086h,08eh,09eh,0bch,0b8h,070h,0e0h,080h,003h,00fh,01fh,01fh,000h,009h	; 8054  .......p........
	defb 009h,03fh,080h,0e0h,0f0h,0f0h,000h,020h,020h,0f8h,07fh,01fh,001h,000h,03eh,01ch	; 8064  .?.....  .....>.
	defb 000h,000h,0fch,0feh,0feh,000h,0f8h,070h,000h,000h,005h,001h,007h,01fh,03fh,03fh	; 8074  .......p......??
	defb 07fh,07fh,040h,000h,0c0h,0f0h,0f8h,0f8h,0fch,0fch,000h,053h,0b7h,053h,000h,07fh	; 8084  ..@........S.S..
	defb 03fh,00fh,000h,094h,0dah,094h,000h,0fch,0f8h,0f0h,000h,00ch,015h,021h,044h,02dh	; 8094  ?............!D-
	defb 01dh,02ch,000h,060h,050h,008h,044h,068h,070h,068h,04dh,02ch,01dh,02dh,044h,021h	; 80a4  .,.`P.DhphM,.-D!
	defb 015h,00ch,064h,068h,070h,068h,044h,008h,050h,060h,00bh,013h,023h,028h,023h,00ah	; 80b4  ..dhphD.P`..#(#.
	defb 02ah,003h,0d0h,088h,054h,0d0h,004h,0d4h,084h,050h,008h,029h,02bh,02bh,001h,028h	; 80c4  *...T....P.)++.(
	defb 012h,00bh,090h,094h,0d4h,0c4h,0d0h,014h,0c8h,050h,000h,001h,003h,006h,00ch,018h	; 80d4  .........P......
	defb 033h,067h,000h,000h,080h,0c0h,060h,030h,098h,0cch,0c7h,067h,033h,018h,00ch,006h	; 80e4  3g....`0...g3...
	defb 003h,001h,0c6h,0cch,098h,030h,060h,0c0h,080h,0ffh,000h,003h,00eh,01fh,019h,018h	; 80f4  .....0`.........
	defb 033h,037h,0ffh,000h,003h,0c0h,0f8h,03eh,086h,0cch,037h,067h,063h,07ch,01fh,003h	; 8104  37.....>..7gc|..
	defb 000h,000h,0cch,0cch,098h,018h,098h,0f0h,070h,0ffh,000h,004h,03fh,03fh,030h,033h	; 8114  ........p...??03
	defb 037h,0ffh,000h,003h,0f8h,0f8h,018h,098h,0d8h,037h,037h,033h,030h,03fh,03fh,000h	; 8124  7........7730??.
	defb 000h,0d8h,0d8h,098h,018h,0f8h,0f8h,0ffh,000h,005h,007h,03fh,078h,063h,037h,000h	; 8134  ...........?xc7.
	defb 000h,0e0h,0f0h,030h,030h,098h,0d8h,037h,037h,01bh,018h,019h,00fh,00eh,000h,0d8h	; 8144  ...00..77.......
	defb 0cch,08ch,03ch,0f8h,0c0h,000h,000h,017h,010h,030h,030h,070h,073h,0f7h,0f7h,0d0h	; 8154  ..<......00ps...
	defb 010h,018h,018h,01ch,09ch,0deh,0deh,0f0h,073h,070h,030h,030h,010h,017h,000h,01eh	; 8164  ........sp00....
	defb 09ch,01ch,018h,018h,010h,0d0h,000h,010h,017h,030h,030h,070h,077h,0f0h,0f7h,010h	; 8174  .........00pw...
	defb 0d0h,018h,018h,01ch,0dch,01eh,0deh,0f7h,073h,070h,030h,030h,017h,010h,000h,0deh	; 8184  ........sp00....
	defb 09ch,01ch,018h,018h,0d0h,010h,000h,010h,010h,030h,037h,070h,073h,0f7h,0f0h,010h	; 8194  .........07ps...
	defb 010h,018h,0d8h,01ch,09ch,0deh,0deh,0f7h,073h,070h,030h,037h,010h,010h,000h,0deh	; 81a4  ........sp07....
	defb 09ch,01ch,018h,0d8h,010h,010h,000h,017h,010h,030h,030h,070h,073h,0f7h,0f0h,0d0h	; 81b4  .........00ps...
	defb 010h,018h,018h,01ch,09ch,0deh,0deh,0f7h,077h,070h,030h,030h,010h,017h,000h,0deh	; 81c4  ........wp00....
	defb 0dch,01ch,018h,018h,010h,0d0h,000h,006h,01ch,037h,063h,043h,023h,05fh,07eh,080h	; 81d4  .........7cC#_~.
	defb 0d0h,0dch,08eh,086h,0cch,0feh,07fh,0cch,084h,084h,086h,0c3h,047h,077h,01eh,03bh	; 81e4  ............Gw.;
	defb 013h,011h,021h,021h,0e2h,0a6h,078h,001h,00dh,01fh,026h,02ch,044h,046h,077h,080h	; 81f4  ..!!..x...&,DFw.
	defb 0d8h,0fch,072h,030h,038h,03dh,0cfh,0f9h,0d1h,050h,058h,028h,028h,014h,00fh,083h	; 8204  ..r08=...PX((...
	defb 002h,084h,0c4h,068h,078h,0fch,0d0h,000h,006h,00eh,013h,023h,043h,041h,073h,080h	; 8214  ...hx......#CAs.
	defb 058h,0f8h,09ch,00ch,00eh,08fh,0f3h,0ech,0c4h,044h,044h,026h,022h,013h,00fh,061h	; 8224  X........DD&"..a
	defb 021h,032h,032h,010h,01ah,0bch,0d0h,0ffh,000h,005h,07bh,007h,007h,0c0h,0ffh,0e0h	; 8234  !22.......{.....
	defb 003h,020h,0c0h,0e0h,0e0h,007h,007h,003h,004h,007h,007h,003h,003h,0e0h,0e0h,0deh	; 8244  . ..............
	defb 0ffh,000h,008h,038h,07ch,07bh,037h,007h,000h,030h,078h,078h,038h,0d0h,0e0h,0e0h	; 8254  ...8|{7..0xx8...
	defb 007h,007h,01bh,0ffh,03ch,003h,018h,000h,0e0h,0ech,0deh,03eh,01ch,0ffh,000h,004h	; 8264  ....<......>....
	defb 01ch,01eh,00fh,00ch,003h,007h,007h,0ffh,000h,003h,006h,01eh,0deh,0ech,0e8h,017h	; 8274  ................
	defb 037h,07bh,078h,060h,0ffh,000h,003h,0e0h,0e0h,0c0h,030h,0f0h,078h,038h,000h,004h	; 8284  7{x`......0.x8..
	defb 006h,007h,004h,008h,0f1h,063h,027h,020h,060h,0e0h,020h,010h,08fh,0c6h,0e4h,027h	; 8294  .....c' `. ....'
	defb 063h,0f1h,008h,004h,007h,007h,006h,0e4h,0c6h,08fh,010h,020h,0e0h,0e0h,060h,002h	; 82a4  c.......... ..`.
	defb 001h,01fh,020h,04fh,05fh,09fh,05fh,040h,080h,0f8h,004h,0f2h,0fah,0f9h,0fah,05fh	; 82b4  .. O_._@......._
	defb 09fh,05fh,04fh,020h,01fh,001h,002h,0fah,0f9h,0fah,0f2h,004h,0f8h,080h,040h,00fh	; 82c4  ._O ..........@.
	defb 010h,023h,04fh,09fh,09fh,0bfh,0bfh,0f0h,008h,0c4h,0f2h,0f9h,0f9h,0fdh,0fdh,0bfh	; 82d4  .#O.............
	defb 0bfh,09fh,09fh,04fh,023h,010h,00fh,0fdh,0fdh,0f9h,0f9h,0f2h,0c4h,008h,0f0h,002h	; 82e4  ...O#...........
	defb 003h,001h,001h,003h,006h,0cch,078h,040h,0c0h,080h,080h,0c0h,060h,033h,01eh,078h	; 82f4  ......x@....`3.x
	defb 0cch,006h,003h,001h,001h,003h,002h,01eh,033h,060h,0c0h,080h,080h,0c0h,040h,01ch	; 8304  ........3`....@.
	defb 014h,014h,07fh,088h,000h,000h,014h,038h,028h,028h,000h,011h,000h,000h,028h,014h	; 8314  .......8((....(.
	defb 014h,07fh,098h,000h,000h,014h,01ch,028h,028h,000h,019h,000h,000h,028h,038h,002h	; 8324  .......((....(8.
	defb 003h,0ffh,001h,004h,0c3h,076h,040h,0c0h,0ffh,080h,004h,0c3h,06eh,076h,0c3h,0ffh	; 8334  .....v@.....nv..
	defb 001h,004h,003h,002h,06eh,0c3h,0ffh,080h,004h,0c0h,040h,0ffh,000h,006h,07fh,07eh	; 8344  ....n.....@....~
	defb 0ffh,000h,006h,0feh,07eh,07eh,0ffh,000h,007h,07eh,0ffh,000h,007h,006h,0ffh,007h	; 8354  ....~~...~......
	defb 007h,060h,0ffh,0e0h,007h,0ffh,007h,007h,006h,0ffh,0e0h,007h,060h,006h,0ffh,007h	; 8364  .`..........`...
	defb 004h,0feh,07fh,07eh,060h,0ffh,0e0h,004h,03fh,0feh,07eh,07eh,000h,0fch,0ffh,007h	; 8374  ...~`...?.~~....
	defb 004h,006h,07eh,000h,03fh,0ffh,0e0h,004h,060h,000h,0ffh,081h,006h,000h,000h,0ffh	; 8384  ..~.?...`.......
	defb 081h,006h,000h,000h,0ffh,081h,006h,000h,000h,0ffh,081h,006h,0ffh,000h,003h,0f0h	; 8394  ................
	defb 080h,080h,0ffh,0f0h,003h,000h,000h,0f0h,080h,080h,0ffh,0e0h,003h,0ffh,0f0h,007h	; 83a4  ................
	defb 000h,0ffh,0e0h,003h,0f0h,0ffh,0e0h,003h,0ffh,000h,005h,0ffh,0f0h,004h,0ffh,000h	; 83b4  ................
	defb 003h,0f0h,0ffh,080h,003h,0e0h,0f0h,0ffh,0e0h,006h,000h,0ffh,0e0h,004h,0ffh,000h	; 83c4  ................
	defb 009h,0ffh,0f0h,003h,0ffh,000h,005h,0f0h,0f0h,080h,0ffh,0e0h,004h,0ffh,000h,004h	; 83d4  ................
	defb 0ffh,080h,003h,0e0h,0ffh,000h,005h,0ffh,0e0h,007h,0ffh,000h,004h,0ffh,0f0h,004h	; 83e4  ................
	defb 0ffh,0e0h,004h,0ffh,000h,004h,0e0h,0ffh,080h,003h,0f0h,0ffh,000h,003h,0ffh,040h	; 83f4  ...............@
	defb 005h,049h,048h,004h,0ffh,040h,005h,049h,048h,0ffh,004h,004h,0ffh,040h,005h,0ffh	; 8404  .IH..@.IH....@..
	defb 004h,003h,0ffh,040h,00bh,046h,048h,0ffh,040h,006h,04fh,049h,048h,046h,046h,0ffh	; 8414  ...@.FH.@.OIHFF.
	defb 040h,005h,048h,046h,046h,0ffh,040h,005h,00fh,00fh,0ffh,00eh,003h,0ffh,0e0h,003h	; 8424  @.HFF.@.........
	defb 00fh,00fh,0ffh,00eh,003h,0ffh,0e0h,006h,0efh,0ffh,00eh,004h,0ffh,0e0h,003h,0efh	; 8434  ................
	defb 0ffh,00eh,004h,0ffh,000h,004h,0ffh,00fh,003h,00eh,0ffh,000h,004h,0ffh,00fh,003h	; 8444  ................
	defb 00eh,0e0h,0efh,00eh,0ffh,000h,005h,0e0h,0efh,00eh,0ffh,000h,005h,0f0h,0ffh,0e0h	; 8454  ................
	defb 007h,0f0h,0f0h,0ffh,0e0h,00ch,0f0h,0f0h,0ffh,0e0h,005h,0f0h,0f0h,0ffh,000h,004h	; 8464  ................
	defb 0f0h,0e0h,0f0h,0e0h,0e0h,0ffh,000h,004h,0f0h,0f0h,0ffh,0e0h,005h,0f0h,0e0h,0f0h	; 8474  ................
	defb 000h,000h,0ffh,0e0h,003h,0f0h,0ffh,000h,005h,0e0h,0f0h,090h,080h,060h,0e0h,0e5h	; 8484  .............`..
	defb 0e0h,0e0h,00eh,0e0h,0e0h,0e7h,070h,050h,050h,040h,0ffh,000h,003h,050h,050h,0f0h	; 8494  ......pPP@...PP.
	defb 005h,005h,0ffh,050h,005h,0f0h,0ffh,000h,004h,0e0h,0f0h,090h,080h,0ffh,000h,003h	; 84a4  ...P............
	defb 0e0h,0e0h,00eh,0e0h,0e0h,060h,0e0h,0e5h,050h,0ffh,040h,003h,0f0h,0e7h,070h,0ffh	; 84b4  .....`..P.@...p.
	defb 050h,005h,0f0h,0e0h,0e0h,0f0h,090h,080h,060h,0e0h,0e3h,0ffh,0e0h,008h,074h,0ffh	; 84c4  P.......`.....t.
	defb 040h,004h,0ffh,000h,003h,0e0h,0e7h,074h,0ffh,040h,003h,0ffh,000h,008h,0e0h,0e0h	; 84d4  @......t.@......
	defb 0ffh,000h,006h,0e0h,0e0h,0f0h,090h,080h,060h,0e0h,0e0h,047h,040h,0ffh,0e0h,004h	; 84e4  ........`..G@...
	defb 00eh,00eh,07eh,047h,0f0h,090h,086h,0ffh,060h,003h,050h,040h,000h,0f0h,0f0h,0e0h	; 84f4  ..~G....`.P@....
	defb 07eh,005h,050h,040h,0ffh,080h,003h,000h,000h,080h,0f0h,0f0h,0ffh,080h,003h,0f0h	; 8504  ~.P@............
	defb 0f0h,000h,0f0h,0f0h,0ffh,000h,006h,0f0h,090h,0ffh,000h,008h,008h,0ffh,060h,003h	; 8514  ..............`.
	defb 050h,004h,000h,0f8h,0f0h,0f0h,0e0h,07eh,005h,040h,080h,080h,0f0h,0ffh,040h,003h	; 8524  P......~.@....@.
	defb 050h,050h,070h,0f0h,0f0h,0ffh,040h,003h,050h,050h,070h,0f0h,0f0h,070h,050h,050h	; 8534  PPp...@.PPp..pPP
	defb 0ffh,040h,003h,000h,0f0h,070h,050h,005h,0ffh,040h,004h,0f0h,0ffh,040h,003h,050h	; 8544  .@...pP..@...@.P
	defb 050h,070h,0f0h,0f0h,0ffh,040h,003h,050h,050h,070h,0f0h,0f0h,070h,050h,050h,0ffh	; 8554  Pp...@.PPp..pPP.
	defb 040h,004h,0f0h,070h,050h,050h,0ffh,040h,004h,0ffh,000h,003h,0f0h,090h,080h,060h	; 8564  @..pPP.@.......`
	defb 060h,0f0h,090h,080h,0ffh,060h,004h,000h,060h,060h,000h,0f0h,090h,080h,060h,060h	; 8574  `....`..``....``
	defb 0f0h,090h,080h,060h,060h,0ffh,000h,004h,0f0h,090h,080h,060h,060h,000h,060h,000h	; 8584  ...``......``.`.
	defb 0f0h,090h,080h,060h,060h,000h,060h,060h,000h,0f0h,090h,080h,060h,060h,000h,060h	; 8594  ...``.``....``.`
	defb 000h,0f0h,090h,080h,060h,060h,0ffh,000h,003h,0ffh,0e0h,004h,00eh,0e0h,000h,000h	; 85a4  ....``..........
	defb 0ffh,0e0h,005h,00eh,0ffh,060h,004h,0ffh,000h,004h,006h,0ffh,060h,003h,0ffh,000h	; 85b4  .....`......`...
	defb 004h,0f0h,0f0h,080h,090h,080h,080h,060h,060h,0f0h,0f0h,080h,0f0h,080h,080h,060h	; 85c4  .......``......`
	defb 060h,0e0h,0f0h,040h,040h,080h,080h,0ffh,0e0h,003h,0f0h,040h,040h,080h,080h,0e0h	; 85d4  `..@@......@@...
	defb 000h,000h,0f0h,080h,090h,080h,080h,060h,060h,000h,0f0h,080h,0f0h,080h,080h,060h	; 85e4  .......``......`
	defb 060h,0e0h,0f0h,040h,040h,080h,080h,0ffh,0e0h,003h,0f0h,040h,040h,080h,080h,0e0h	; 85f4  `..@@......@@...
	defb 000h,000h,0f0h,090h,090h,040h,040h,050h,070h,000h,0f0h,090h,090h,040h,040h,050h	; 8604  .....@@Pp....@@P
	defb 070h,050h,050h,0ffh,040h,006h,050h,050h,0ffh,040h,006h,0f0h,090h,040h,050h,050h	; 8614  pPP.@.PP.@...@PP
	defb 070h,050h,050h,0f0h,090h,040h,050h,050h,070h,0ffh,050h,003h,0ffh,040h,005h,000h	; 8624  pPP..@PPp.P..@..
	defb 000h,050h,0ffh,040h,005h,000h,000h,0ffh,0f0h,006h,0f6h,080h,070h,070h,0ffh,007h	; 8634  .P.@........pp..
	defb 003h,070h,07fh,079h,048h,046h,046h,040h,004h,004h,040h,040h,080h,056h,056h,0ffh	; 8644  .p.yHFF@..@@.VV.
	defb 050h,005h,000h,0ffh,0f0h,005h,060h,080h,000h,0ffh,070h,005h,0f0h,090h,080h,060h	; 8654  P.....`...p....`
	defb 060h,0ffh,040h,005h,080h,060h,060h,0ffh,050h,005h,000h,0f0h,0ffh,0e0h,003h,060h	; 8664  `.@..``.P......`
	defb 080h,090h,000h,0f0h,0ffh,070h,003h,060h,080h,090h,0f0h,000h,060h,080h,090h,080h	; 8674  .....p.`....`...
	defb 060h,060h,0f0h,000h,060h,0f0h,090h,080h,060h,060h,000h,0f0h,0ffh,0e0h,006h,0ffh	; 8684  ``..`...``......
	defb 000h,008h,0f0h,0ffh,0e0h,003h,060h,080h,090h,0f0h,0f0h,0ffh,070h,003h,060h,080h	; 8694  ......`.....p.`.
	defb 090h,0f0h,000h,0f0h,090h,080h,060h,060h,090h,080h,000h,0f0h,090h,080h,060h,060h	; 86a4  ......``......``
	defb 0f0h,080h,0ffh,060h,003h,090h,080h,080h,0f0h,000h,0ffh,060h,003h,090h,080h,080h	; 86b4  ...`.......`....
	defb 0f0h,0ffh,000h,004h,0f0h,090h,080h,060h,060h,0ffh,000h,003h,0f0h,090h,080h,0ffh	; 86c4  .......``.......
	defb 060h,007h,0ffh,000h,003h,0ffh,080h,003h,060h,060h,0ffh,000h,003h,0ffh,060h,003h	; 86d4  `.......``....`.
	defb 0ffh,080h,003h,090h,090h,0ffh,060h,004h,080h,080h,0ffh,090h,004h,0ffh,080h,003h	; 86e4  ......`.........
	defb 060h,060h,000h,090h,090h,0ffh,080h,003h,060h,060h,0ffh,000h,003h,060h,060h,080h	; 86f4  ``......``...``.
	defb 080h,090h,090h,000h,000h,060h,060h,080h,080h,0ffh,090h,004h,080h,080h,060h,060h	; 8704  .....``.......``
	defb 000h,000h,090h,090h,080h,080h,060h,0ffh,000h,006h,090h,080h,080h,060h,060h,000h	; 8714  ......`......``.
	defb 000h,0f0h,090h,090h,080h,090h,080h,080h,0ffh,060h,003h,0ffh,000h,004h,080h,0ffh	; 8724  .........`......
	defb 060h,005h,0ffh,000h,003h,0f0h,090h,080h,060h,060h,080h,060h,0f0h,090h,080h,080h	; 8734  `.......``.`....
	defb 0f0h,090h,080h,080h,060h,080h,0ffh,060h,005h,000h,0ffh,060h,004h,080h,060h,060h	; 8744  ....`..`...`..``
	defb 000h,0ffh,0f0h,008h,0ffh,060h,006h,0ffh,0f0h,004h,090h,0ffh,060h,005h,0f0h,0f0h	; 8754  .....`......`...
	defb 060h,0ffh,090h,005h,000h,000h,0ffh,0f0h,006h,000h,000h,0ffh,060h,00ch,000h,000h	; 8764  `...........`...
	defb 0ffh,090h,006h,0ffh,000h,005h,060h,0ffh,0e0h,003h,080h,0ffh,000h,003h,060h,0ffh	; 8774  ......`.......`.
	defb 0e0h,003h,080h,090h,080h,060h,060h,0ffh,0e0h,003h,0f0h,0f0h,080h,060h,060h,0ffh	; 8784  .....``......``.
	defb 0e0h,003h,0f0h,0ffh,000h,005h,060h,0e0h,0e0h,0ffh,000h,005h,060h,0ffh,0e0h,003h	; 8794  ......`.....`...
	defb 080h,090h,080h,060h,060h,0e0h,0f0h,0e0h,080h,0f0h,080h,060h,060h,0e0h,0f0h,000h	; 87a4  ...``......``...
	defb 000h,060h,080h,090h,080h,060h,060h,000h,000h,060h,0f0h,090h,080h,060h,060h,0e0h	; 87b4  .`...``..`...``.
	defb 0f0h,0e0h,0f0h,0ffh,0e0h,003h,0f0h,0e0h,0f0h,0e0h,0f0h,0ffh,0e0h,003h,0f0h,0ffh	; 87c4  ................
	defb 000h,004h,060h,080h,090h,080h,0ffh,000h,004h,060h,0f0h,090h,080h,060h,060h,0f0h	; 87d4  ..`......`...``.
	defb 0e0h,0e0h,0f0h,0e0h,0f0h,060h,060h,0f0h,0e0h,0e0h,0f0h,0e0h,0f0h,000h,000h,0ffh	; 87e4  .....``.........
	defb 0e0h,006h,000h,000h,0ffh,0e0h,007h,000h,090h,060h,0e0h,0f0h,0f0h,0e0h,0e0h,000h	; 87f4  .........`......
	defb 0f0h,060h,0e0h,0f0h,0f0h,0ffh,0e0h,008h,000h,0ffh,0e0h,007h,000h,080h,090h,080h	; 8804  .`..............
	defb 060h,0e0h,0f0h,0f0h,0e0h,080h,0f0h,080h,060h,0e0h,0f0h,0f0h,0e0h,000h,000h,0ffh	; 8814  `.......`.......
	defb 0f0h,003h,080h,090h,080h,000h,000h,0ffh,0f0h,003h,080h,0f0h,080h,060h,060h,0ffh	; 8824  .............``.
	defb 040h,003h,0ffh,000h,003h,060h,060h,0ffh,040h,003h,0ffh,000h,006h,0f0h,0f0h,080h	; 8834  @....``.@.......
	defb 090h,080h,0ffh,000h,003h,0f0h,0f0h,080h,0f0h,080h,060h,060h,040h,040h,0ffh,000h	; 8844  ..........``@@..
	defb 004h,060h,060h,040h,040h,0ffh,000h,006h,060h,080h,009h,090h,060h,0ffh,000h,003h	; 8854  .``@@...`...`...
	defb 060h,0f0h,090h,080h,060h,000h,0f0h,0e0h,000h,0f0h,0e0h,070h,050h,040h,0f0h,0e0h	; 8864  `...`......pP@..
	defb 000h,0f0h,0e0h,070h,050h,040h,000h,000h,060h,080h,090h,080h,060h,0ffh,000h,003h	; 8874  ...pP@..`...`...
	defb 060h,0f0h,090h,080h,060h,000h,0f0h,0e0h,000h,00fh,00eh,007h,005h,004h,0f0h,0e0h	; 8884  `...`...........
	defb 000h,00fh,00eh,007h,005h,004h,000h,070h,0ffh,050h,004h,090h,060h,000h,070h,0ffh	; 8894  .......p.P..`.p.
	defb 050h,004h,090h,0ffh,060h,003h,090h,0ffh,050h,004h,070h,0e0h,080h,090h,0ffh,050h	; 88a4  P...`...P.p....P
	defb 004h,070h,000h,070h,050h,0ffh,040h,004h,090h,000h,070h,050h,0ffh,040h,004h,0ffh	; 88b4  .p.pP.@...pP.@..
	defb 090h,003h,0ffh,040h,003h,050h,050h,070h,0f0h,090h,0ffh,040h,003h,050h,050h,070h	; 88c4  ...@.PPp...@.PPp
	defb 0f0h,0ffh,050h,006h,080h,0f0h,0ffh,070h,006h,0f0h,060h,0f0h,0ffh,040h,006h,060h	; 88d4  ..P....p..`..@.`
	defb 0f0h,0ffh,070h,006h,000h,000h,0f0h,0ffh,050h,004h,0ffh,000h,003h,0f0h,0ffh,070h	; 88e4  ..p.....P......p
	defb 004h,000h,0f0h,0ffh,040h,004h,0ffh,000h,003h,0f0h,0ffh,070h,004h,0ffh,000h,003h	; 88f4  ....@......p....
	defb 0ffh,060h,006h,009h,008h,0ffh,060h,006h,090h,080h,0ffh,0a0h,005h,0a6h,0a6h,060h	; 8904  .`....`........`
	defb 0ffh,0a0h,008h,0ffh,060h,006h,090h,080h,0ffh,060h,006h,009h,008h,0ffh,0a0h,00dh	; 8914  ....`....`......
	defb 0a6h,0a6h,060h,000h,0ffh,040h,005h,04bh,04bh,000h,0ffh,040h,005h,04bh,04bh,040h	; 8924  ..`..@.KK..@.KK@
	defb 0ffh,060h,006h,0f0h,040h,0ffh,060h,006h,0f0h,0ffh,000h,003h,0ffh,040h,003h,004h	; 8934  .`..@.`......@..
	defb 004h,0ffh,000h,003h,0ffh,040h,003h,045h,004h,040h,040h,0ffh,060h,005h,0f0h,040h	; 8944  .....@.E.@@.`..@
	defb 040h,0ffh,060h,005h,0f0h,0ffh,090h,003h,080h,080h,060h,060h,030h,0ffh,090h,004h	; 8954  @.`.......``0...
	defb 080h,080h,060h,0ffh,030h,003h,020h,0ffh,0c0h,005h,0ffh,030h,003h,0ffh,020h,003h	; 8964  ..`.0. ....0.. .
	defb 0c0h,0c0h,060h,0e0h,0e0h,0f0h,000h,0e0h,0e0h,0f0h,060h,0ffh,0e0h,003h,000h,0e0h	; 8974  ..`.......`.....
	defb 0e0h,0f0h,0e0h,0efh,0efh,000h,060h,060h,000h,000h,0ffh,0e0h,003h,000h,060h,060h	; 8984  ......``......``
	defb 000h,000h,060h,0e0h,0f0h,0ffh,0e0h,003h,0f0h,0e0h,060h,000h,0ffh,0e0h,004h,0f0h	; 8994  ..`.......`.....
	defb 0e0h,000h,090h,080h,060h,000h,0f0h,0e0h,0e0h,000h,0f0h,080h,060h,000h,0f0h,0e0h	; 89a4  ....`.......`...
	defb 0e0h,000h,0ffh,0e0h,007h,000h,0ffh,0f0h,007h,0ffh,0e0h,008h,0ffh,0f0h,009h,070h	; 89b4  ...............p
	defb 0ffh,0e0h,006h,0f0h,070h,0ffh,0e0h,00dh,040h,0ffh,0e0h,007h,040h,000h,0f0h,0ffh	; 89c4  ....p...@...@...
	defb 0e0h,004h,080h,090h,000h,000h,0ffh,0f0h,004h,080h,0f0h,080h,060h,060h,070h,050h	; 89d4  ............``pP
	defb 0ffh,040h,003h,080h,060h,060h,070h,050h,040h,040h,0ffh,000h,003h,0ffh,0e0h,004h	; 89e4  .@..``pP@@......
	defb 090h,080h,0ffh,000h,003h,0ffh,0f0h,003h,090h,0f0h,060h,060h,080h,0ffh,040h,003h	; 89f4  ..........``..@.
	defb 000h,000h,060h,060h,080h,0f0h,0f0h,050h,050h,0ffh,000h,004h,0f0h,0e0h,0e0h,080h	; 8a04  ..``...PP.......
	defb 060h,0ffh,000h,003h,0f0h,0e0h,0f0h,080h,0f0h,060h,080h,090h,0e0h,0e0h,050h,000h	; 8a14  `........`....P.
	defb 000h,060h,080h,090h,0f0h,0e0h,050h,0ffh,000h,005h,0ffh,0f0h,003h,060h,060h,000h	; 8a24  .`....P......``.
	defb 000h,0ffh,0f0h,004h,060h,0f0h,080h,090h,080h,0f0h,0f0h,040h,040h,000h,080h,090h	; 8a34  ....`......@@...
	defb 080h,0ffh,040h,003h,000h,000h,040h,0ffh,0f0h,004h,090h,080h,0f0h,040h,0ffh,0f0h	; 8a44  ..@...@......@..
	defb 004h,090h,0f0h,0f0h,080h,080h,0e0h,070h,050h,040h,040h,000h,080h,080h,0e0h,070h	; 8a54  .......pP@@....p
	defb 050h,040h,040h,000h,040h,040h,0ffh,0f0h,004h,080h,060h,040h,040h,0ffh,0f0h,005h	; 8a64  P@@.@@....`@@...
	defb 060h,080h,090h,0e0h,070h,050h,070h,040h,000h,080h,090h,0e0h,070h,050h,070h,040h	; 8a74  `...pPp@....pPp@
	defb 000h,040h,040h,0f0h,0e0h,0f0h,060h,060h,0f8h,040h,040h,0f0h,0e0h,0f0h,060h,0f0h	; 8a84  .@@...``.@@...`.
	defb 080h,090h,080h,0e0h,070h,0f0h,040h,080h,000h,090h,080h,0e0h,070h,0f0h,040h,080h	; 8a94  ....p.@.....p.@.
	defb 000h,0e0h,0ffh,0f0h,004h,060h,060h,0f8h,0e0h,0ffh,0f0h,004h,060h,0f0h,080h,090h	; 8aa4  .....``.....`...
	defb 0f0h,0e0h,070h,0f0h,040h,040h,000h,090h,0f0h,0e0h,070h,0f0h,040h,040h,000h,0e0h	; 8ab4  ..p.@@....p.@@..
	defb 090h,080h,090h,0ffh,080h,004h,0e0h,090h,080h,090h,080h,080h,090h,090h,0ffh,080h	; 8ac4  ................
	defb 003h,060h,080h,0ffh,060h,003h,0ffh,080h,003h,060h,080h,0ffh,060h,003h,0e0h,090h	; 8ad4  .`..`....`..`...
	defb 080h,090h,0ffh,080h,004h,0e0h,090h,080h,090h,080h,080h,090h,090h,0ffh,080h,003h	; 8ae4  ................
	defb 060h,080h,0ffh,060h,003h,0ffh,080h,003h,060h,080h,0ffh,060h,003h,000h,090h,080h	; 8af4  `..`....`..`....
	defb 090h,0ffh,080h,004h,0e0h,090h,080h,090h,080h,080h,090h,090h,0ffh,080h,003h,060h	; 8b04  ...............`
	defb 080h,0ffh,060h,003h,0ffh,080h,003h,060h,080h,0ffh,060h,003h,0ffh,000h,005h,080h	; 8b14  ..`....`..`.....
	defb 09eh,06eh,0f0h,0e0h,070h,050h,040h,0f0h,090h,060h,060h,080h,090h,0ffh,0f0h,005h	; 8b24  .n..pP@..``.....
	defb 064h,085h,090h,0ffh,000h,008h,0f0h,0f0h,080h,060h,060h,000h,0e0h,070h,050h,040h	; 8b34  d........``..pP@
	defb 0e0h,060h,060h,080h,090h,080h,0ffh,0f0h,004h,000h,080h,090h,080h,020h,050h,0ffh	; 8b44  .``.......... P.
	defb 000h,004h,0e0h,070h,050h,040h,080h,060h,080h,0ffh,000h,003h,0f0h,0e0h,0e0h,060h	; 8b54  ...pP@.`.......`
	defb 080h,090h,080h,060h,0e0h,0f0h,0ffh,000h,003h,090h,080h,060h,0ffh,0f0h,004h,000h	; 8b64  ...`.......`....
	defb 0ffh,050h,005h,090h,080h,060h,0ffh,0e0h,004h,0f0h,090h,0f0h,080h,060h,080h,090h	; 8b74  .P...`.......`..
	defb 040h,0ffh,050h,004h,060h,080h,090h,0ffh,0e0h,005h,0ffh,0f0h,004h,0c0h,020h,030h	; 8b84  @.P.`......... 0
	defb 0ffh,0f0h,005h,0c0h,020h,030h,0f0h,0f0h,030h,020h,0c0h,040h,040h,0ffh,0f0h,003h	; 8b94  .... 0..0 .@@...
	defb 030h,020h,0c0h,040h,040h,0ffh,0f0h,004h,0ffh,060h,003h,080h,090h,0ffh,0f0h,003h	; 8ba4  0 .@@....`......
	defb 0ffh,060h,004h,090h,0f0h,0f0h,090h,080h,0ffh,060h,003h,0ffh,0f0h,003h,090h,080h	; 8bb4  .`.......`......
	defb 0ffh,060h,003h,0ffh,0f0h,003h,070h,0ffh,0e0h,006h,0f0h,070h,0ffh,0e0h,006h,0f0h	; 8bc4  .`....p....p....
	defb 0ffh,070h,007h,0f0h,0ffh,070h,007h,0f0h,0e0h,0e0h,0feh,0e0h,004h,000h,0e0h,0f0h	; 8bd4  .p...p..........
	defb 0e0h,0e0h,00fh,0e0h,004h,000h,0ffh,0e0h,003h,0f4h,0e0h,004h,000h,0e0h,040h,0e0h	; 8be4  ..............@.
	defb 0e0h,00fh,0e0h,004h,000h,0f0h,040h,0f0h,070h,0ffh,0e0h,003h,0f0h,0f0h,0e0h,0f0h	; 8bf4  ......@.p.......
	defb 070h,0ffh,0e0h,003h,0f0h,0f0h,0e0h,070h,040h,040h,0ffh,0e0h,003h,0ffh,070h,003h	; 8c04  p......p@@....p.
	defb 040h,040h,0ffh,0e0h,003h,070h,070h,0ffh,000h,005h,00fh,0feh,0e0h,0ffh,000h,005h	; 8c14  @@...pp.........
	defb 00fh,0feh,0e0h,0e0h,004h,004h,0ffh,000h,005h,0e0h,004h,004h,0ffh,000h,005h,0ffh	; 8c24  ................
	defb 050h,008h,0ffh,0e0h,008h,0ffh,050h,008h,0ffh,0e0h,008h,0ffh,050h,005h,0f5h,0feh	; 8c34  P.....P.....P...
	defb 0ffh,0e0h,006h,0feh,0feh,0e0h,0e0h,004h,045h,0ffh,050h,005h,0e0h,004h,04eh,0ffh	; 8c44  ........E.P...N.
	defb 0e0h,005h,00fh,0f0h,0ffh,0f4h,005h,00eh,00fh,0f0h,0ffh,0f4h,005h,00eh,00fh,0f0h	; 8c54  ................
	defb 0ffh,0f4h,005h,00eh,00fh,0f0h,0ffh,0f4h,005h,00eh,0ffh,0ffh	; 8c64  ............

; ----------------------------------------------------------------------
; DATOS suelos_y_paredes: Comprimidos: tres letras por nivel, 240 bytes de
;   dibujo y 240 de color
;   0x8c70..0x8e1f  (431 bytes)
DATA_suelos_y_paredes:
	defb 000h,022h,077h,055h,06eh,0dbh,0edh,0bbh,07fh,0ffh,03eh,005h,0ffh,000h,003h,0ffh	; 8c70  ."wUn.....>.....
	defb 07eh,006h,000h,000h,022h,077h,055h,06eh,0dbh,0edh,0bbh,07fh,0ffh,03eh,005h,0ffh	; 8c80  ~..."wUn.....>..
	defb 000h,003h,0ffh,07eh,006h,000h,000h,022h,077h,055h,06eh,0dbh,0edh,0bbh,07fh,0ffh	; 8c90  ...~..."wUn.....
	defb 03eh,005h,0ffh,000h,003h,011h,0ddh,0ddh,022h,0ddh,0ddh,000h,000h,022h,077h,055h	; 8ca0  >......."...."wU
	defb 06eh,0dbh,0edh,0bbh,07fh,03eh,022h,03ah,03ah,03eh,0ffh,000h,003h,011h,0ddh,0ddh	; 8cb0  n....>"::>......
	defb 0eeh,011h,0ddh,0ddh,000h,022h,077h,055h,06eh,0dbh,0edh,0bbh,000h,038h,06eh,04bh	; 8cc0  ....."wUn....8nK
	defb 035h,02ah,014h,000h,024h,059h,06eh,0dbh,0b5h,02ah,052h,028h,000h,022h,077h,055h	; 8cd0  5*..$Yn..*R(."wU
	defb 06eh,0dbh,0edh,0bbh,024h,039h,06eh,04bh,035h,02ah,014h,000h,024h,059h,06eh,0dbh	; 8ce0  n...$9nK5*..$Yn.
	defb 0b5h,02ah,052h,028h,000h,022h,077h,055h,06eh,0dbh,0edh,0bbh,07fh,03eh,022h,03ah	; 8cf0  .*R(."wUn....>":
	defb 03ah,03eh,0ffh,000h,003h,011h,0ffh,0ddh,005h,000h,000h,022h,077h,055h,06eh,0dbh	; 8d00  :>........."wUn.
	defb 0edh,0bbh,07fh,0ffh,03eh,005h,0ffh,000h,003h,011h,0ddh,0ddh,0eeh,011h,0ddh,0ddh	; 8d10  ....>...........
	defb 000h,022h,077h,055h,06eh,0dbh,0edh,0bbh,07fh,03eh,03eh,022h,03ah,03eh,000h,000h	; 8d20  ."wUn....>>":>..
	defb 07fh,0ffh,03fh,006h,000h,000h,022h,077h,055h,06eh,0dbh,0edh,0bbh,07fh,0ffh,03eh	; 8d30  ..?..."wUn.....>
	defb 005h,0ffh,000h,003h,081h,0fdh,0fdh,000h,081h,0fdh,0fdh,000h,0f0h,0f0h,023h,023h	; 8d40  ..............##
	defb 0c2h,0c0h,0c0h,0f0h,0f0h,0ffh,080h,004h,000h,000h,00eh,007h,0ffh,047h,005h,007h	; 8d50  .............G..
	defb 000h,0f0h,0f0h,057h,057h,045h,040h,040h,030h,0f0h,0ffh,0c0h,004h,000h,000h,00fh	; 8d60  ...WWE@@0.......
	defb 00fh,0ffh,08fh,005h,00fh,000h,0f0h,0f0h,023h,023h,0c2h,0c0h,0c0h,0f0h,0f0h,0ffh	; 8d70  ........##......
	defb 040h,004h,000h,000h,009h,0ffh,080h,003h,008h,080h,080h,008h,000h,0f0h,0f0h,023h	; 8d80  @..............#
	defb 023h,0c2h,0c0h,0c0h,0f0h,0f0h,0ffh,080h,004h,000h,000h,007h,0ffh,050h,003h,075h	; 8d90  #............P.u
	defb 0ffh,050h,003h,000h,0f0h,0f0h,057h,057h,045h,040h,040h,000h,0ffh,060h,006h,000h	; 8da0  .P....WWE@@..`..
	defb 0ffh,080h,008h,000h,090h,090h,089h,089h,0ffh,080h,003h,040h,050h,050h,070h,050h	; 8db0  ...........@PPpP
	defb 050h,040h,000h,0ffh,040h,008h,000h,0f0h,0f0h,057h,057h,045h,040h,040h,0f0h,0f0h	; 8dc0  P@..@....WWE@@..
	defb 0ffh,080h,004h,000h,000h,00fh,0ffh,0e0h,006h,00eh,000h,090h,090h,089h,089h,0ffh	; 8dd0  ................
	defb 080h,003h,0f0h,0f0h,0ffh,040h,004h,000h,000h,002h,0ffh,0c0h,003h,02ch,0ffh,0c0h	; 8de0  .....@.......,..
	defb 003h,000h,090h,090h,089h,089h,0ffh,080h,003h,0f0h,0f0h,0ffh,050h,004h,000h,000h	; 8df0  ............P...
	defb 0f0h,0f0h,0ffh,0e0h,005h,000h,000h,090h,090h,089h,089h,0ffh,080h,003h,0f0h,0f0h	; 8e00  ................
	defb 0ffh,080h,004h,000h,000h,007h,0ffh,050h,003h,007h,0ffh,050h,003h,0ffh,0ffh	; 8e10  .......P...P...

; ----------------------------------------------------------------------
; DATOS columnas_nivel_1: Que trozo va en cada una de las 480 columnas; FF,
;   trozo y cuantas veces
;   0x8e1f..0x8eb3  (148 bytes)
DATA_columnas_nivel_1:
	defb 0ffh,000h,008h,0ffh,001h,004h,0ffh,002h,006h,000h,0ffh,003h,015h,0ffh,004h,015h	; 8e1f  ................
	defb 0ffh,005h,00dh,0ffh,006h,004h,0ffh,005h,003h,0ffh,007h,003h,0ffh,008h,007h,0ffh	; 8e2f  ................
	defb 009h,006h,00ah,0ffh,00bh,038h,0ffh,00ch,006h,0ffh,00dh,01ah,0ffh,00eh,008h,0ffh	; 8e3f  .....8..........
	defb 00fh,006h,0ffh,010h,012h,0ffh,011h,014h,012h,012h,0ffh,013h,003h,0ffh,014h,008h	; 8e4f  ................
	defb 015h,015h,016h,016h,017h,017h,0ffh,018h,006h,0ffh,019h,004h,0ffh,01ah,004h,0ffh	; 8e5f  ................
	defb 01bh,003h,01ch,0ffh,01dh,003h,01eh,01eh,0ffh,00dh,028h,0ffh,01fh,006h,0ffh,00dh	; 8e6f  ..........(.....
	defb 022h,0ffh,020h,012h,0ffh,00dh,016h,021h,021h,022h,023h,023h,0ffh,024h,006h,025h	; 8e7f  ". ....!!"##.$.%
	defb 025h,026h,027h,028h,028h,0ffh,029h,006h,02ah,0ffh,02bh,003h,02ch,02ch,02dh,02eh	; 8e8f  %&'((.).*.+.,,-.
	defb 02eh,0ffh,02fh,003h,030h,0ffh,031h,003h,032h,0ffh,033h,00ch,0ffh,034h,007h,035h	; 8e9f  ../.0.1.2.3..4.5
	defb 035h,0ffh,036h,013h	; 8eaf

; ----------------------------------------------------------------------
; DATOS trozos_nivel_1: 55 trozos de columna de 11 bytes: 44 letras de dos
;   bits. 5x repite la letra x
;   0x8eb3..0x9097  (484 bytes)
DATA_trozos_nivel_1:
	defb 053h,00bh,050h,003h,003h,053h,00ah,003h,053h,007h,0c0h,050h,002h,003h,0bah,0ech	; 8eb3  S.P..S..S..P....
	defb 050h,004h,003h,0c0h,050h,002h,003h,0efh,0bch,000h,0aeh,0e8h,000h,003h,0aeh,0c0h	; 8ec3  P...P...........
	defb 000h,003h,0bah,0ech,000h,0aeh,0e8h,000h,003h,0aeh,0c0h,000h,003h,0ffh,0fch,000h	; 8ed3  ................
	defb 0f1h,0bch,000h,003h,0aeh,0c0h,000h,003h,0fch,050h,002h,0ffh,0fch,000h,003h,0c0h	; 8ee3  .........P......
	defb 050h,002h,003h,0fch,050h,002h,0ffh,0fch,000h,003h,0c0h,050h,006h,06fh,0fch,000h	; 8ef3  P...P......P.o..
	defb 003h,0c0h,050h,006h,0fah,0bch,000h,003h,0c0h,050h,002h,03ah,0ach,050h,002h,0ffh	; 8f03  ..P......P.:.P..
	defb 0fch,000h,003h,0c0h,050h,002h,03fh,0feh,0a0h,02ah,0ffh,0fch,000h,003h,0c0h,050h	; 8f13  ....P.?..*.....P
	defb 009h,003h,0aah,0bah,0aeh,0aeh,0bbh,000h,0eeh,0bah,0bah,0aeh,0aah,0c0h,050h,009h	; 8f23  ..............P.
	defb 001h,0fah,0bah,0c0h,000h,003h,0bbh,0bbh,0bch,00eh,0bfh,0ebh,0c0h,050h,005h,03ah	; 8f33  .............P.:
	defb 0ach,00fh,0eah,0bfh,0c0h,050h,009h,0ffh,0eah,0b0h,00fh,053h,002h,0f0h,050h,004h	; 8f43  .....P.....S..P.
	defb 0ffh,0eah,0b0h,00fh,0fbh,0efh,0bfh,053h,003h,000h,0ffh,0fch,050h,003h,003h,0ffh	; 8f53  .......S....P...
	defb 0c0h,050h,003h,003h,0fch,050h,009h,003h,0fch,002h,0ffh,0f8h,050h,003h,03ah,0fah	; 8f63  .P...P......P.:.
	defb 0c0h,003h,0fch,002h,0f0h,0f8h,003h,0beh,0c0h,03fh,0ffh,0c0h,003h,0fch,002h,0c0h	; 8f73  .........?......
	defb 038h,003h,0ffh,0c0h,03fh,0ffh,0c0h,003h,0fch,003h,0c0h,03ch,003h,0ffh,0c0h,000h	; 8f83  8...?......<....
	defb 0eeh,0c0h,003h,0fch,003h,0c0h,03ch,003h,053h,002h,000h,0ffh,0c0h,003h,0fch,050h	; 8f93  ......<.S......P
	defb 002h,03ch,003h,053h,002h,000h,0ffh,0c0h,003h,0fch,050h,002h,03ch,050h,004h,0ffh	; 8fa3  .<.S......P.<P..
	defb 0c0h,003h,053h,009h,0c0h,003h,0c0h,050h,003h,003h,0ebh,0c0h,050h,003h,003h,0bah	; 8fb3  ..S....P....P...
	defb 0eah,0c0h,000h,003h,0abh,0aeh,0ach,050h,002h,0ebh,0fch,00eh,0bfh,053h,002h,0f0h	; 8fc3  .......P.....S..
	defb 050h,004h,0efh,0fch,00fh,0f0h,000h,003h,0f0h,050h,004h,0efh,0fch,00fh,0f0h,000h	; 8fd3  P........P......
	defb 003h,0ffh,0aah,0beh,0aah,080h,0efh,0fch,00fh,0f0h,03bh,003h,053h,004h,0c0h,0efh	; 8fe3  ..........;.S...
	defb 0fch,050h,002h,03fh,003h,0ffh,0c0h,050h,003h,003h,0fch,050h,002h,02ah,003h,0f0h	; 8ff3  .P.?...P...P.*..
	defb 050h,004h,003h,0feh,052h,002h,0bfh,003h,0f0h,050h,004h,003h,053h,004h,003h,0f0h	; 9003  P...R....P..S...
	defb 000h,03fh,0abh,0c0h,003h,0ffh,00fh,0f0h,0ffh,003h,0ffh,0c0h,03fh,0ffh,0c0h,003h	; 9013  .?..........?...
	defb 0fch,003h,0c0h,03fh,003h,0ffh,0c0h,03fh,0ffh,0c0h,003h,0f8h,002h,080h,020h,003h	; 9023  ...?...?...... .
	defb 0ffh,0c0h,03fh,0ffh,0c0h,003h,0fch,003h,0c0h,030h,003h,0ffh,0c0h,000h,0eah,0c0h	; 9033  ..?......0......
	defb 003h,0fch,003h,0c0h,030h,053h,002h,0c0h,000h,0efh,0c0h,003h,0f0h,050h,003h,053h	; 9043  ....0S.......P.S
	defb 003h,0c0h,053h,003h,0fch,050h,007h,053h,003h,0fch,00eh,0bah,0ebh,053h,007h,0fch	; 9053  ..S..P.S.....S..
	defb 00eh,0bah,0ebh,0c0h,050h,004h,0efh,0ffh,0fch,00eh,0bah,0ebh,0c0h,03fh,0ffh,0feh	; 9063  ....P........?..
	defb 0c0h,0efh,0ffh,0c0h,050h,004h,03fh,0ffh,0feh,0c0h,0efh,0ffh,0c0h,03ah,052h,003h	; 9073  ....P.?......:R.
	defb 0bfh,0ffh,0feh,0c0h,0efh,0ffh,0c3h,053h,006h,0feh,0c0h,0efh,053h,008h,0feh,0c0h	; 9083  .......S....S...
	defb 0efh,0ffh,050h,000h	; 9093

; ----------------------------------------------------------------------
; DATOS enemigos_nivel_1: 138, en cuatro listas: fila, columna, tipo y golpes
;   con manera de moverse; FF, valor y cuantos
;   0x9097..0x91fc  (357 bytes)
DATA_enemigos_nivel_1:
	defb 08ah,017h,01bh,01fh,023h,027h,002h,018h,002h,018h,002h,0ffh,018h,003h,023h,025h	; 9097  ....#'........#%
	defb 027h,029h,0ffh,007h,003h,014h,003h,005h,007h,014h,019h,019h,023h,025h,027h,029h	; 90a7  ')..........#%')
	defb 019h,019h,0ffh,014h,003h,023h,025h,027h,029h,0ffh,005h,008h,023h,025h,027h,029h	; 90b7  .....#%')...#%')
	defb 001h,004h,007h,00ah,00dh,010h,013h,016h,019h,01ch,01fh,022h,025h,028h,014h,016h	; 90c7  ..........."%(..
	defb 020h,020h,005h,009h,00dh,011h,00ah,00ah,026h,028h,00ah,009h,00bh,01eh,001h,004h	; 90d7    ......&(......
	defb 007h,00ah,00dh,010h,013h,016h,019h,01ch,01fh,022h,025h,028h,001h,004h,007h,00ah	; 90e7  ........."%(....
	defb 00dh,010h,013h,016h,019h,01ch,01fh,022h,025h,028h,005h,009h,00dh,011h,01bh,01fh	; 90f7  ......."%(......
	defb 023h,027h,004h,00ah,004h,00ah,026h,028h,004h,00ah,002h,004h,006h,008h,00ah,00ch	; 9107  #'....&(........
	defb 00eh,004h,006h,008h,00ah,001h,0ffh,028h,005h,054h,058h,05ah,05ch,060h,060h,064h	; 9117  .......(.TXZ\``d
	defb 068h,0ffh,06eh,004h,07eh,084h,08ah,0b8h,0ffh,0bah,003h,0beh,0c4h,0cah,0ffh,0ceh	; 9127  h.n.~...........
	defb 004h,0d4h,0dah,0e2h,0e6h,0eah,0ffh,0f2h,004h,0fch,000h,004h,008h,00ch,010h,014h	; 9137  ................
	defb 018h,030h,034h,038h,03ch,0ffh,070h,00eh,07ah,07ah,0b2h,0b6h,0ffh,0c8h,004h,002h	; 9147  .048<.p.zz......
	defb 006h,008h,008h,00ah,01ah,01ah,01eh,0ffh,060h,00eh,0ffh,0b0h,00eh,0ffh,008h,008h	; 9157  ........`.......
	defb 042h,042h,046h,046h,048h,048h,04ah,04ah,0ffh,05ch,007h,078h,07ch,080h,084h,096h	; 9167  BBFFHHJJ.\.x|...
	defb 0ffh,050h,005h,0ffh,00ch,00fh,080h,0ffh,00ch,003h,080h,058h,058h,0ffh,078h,004h	; 9177  .P.........XX.x.
	defb 088h,088h,0ffh,00ch,003h,0ffh,050h,004h,00ch,0ffh,00dh,007h,0ffh,059h,004h,0ffh	; 9187  ......P......Y..
	defb 00dh,00eh,079h,079h,04dh,04dh,0ffh,00dh,004h,0ffh,052h,005h,07ah,07ah,05ah,0ffh	; 9197  ..yyMM....R.zzZ.
	defb 00eh,01ch,0ffh,00fh,008h,0ffh,04fh,004h,053h,053h,04fh,04fh,0ffh,07bh,007h,0ffh	; 91a7  ......O.SSOO.{..
	defb 08bh,004h,05fh,0ffh,008h,005h,0ffh,010h,00fh,04bh,0ffh,010h,003h,04bh,056h,056h	; 91b7  .._......K...KVV
	defb 0ffh,02ah,004h,01dh,01dh,0ffh,015h,003h,0ffh,008h,004h,0ffh,010h,008h,0ffh,056h	; 91c7  .*.............V
	defb 004h,0ffh,010h,00eh,02ah,02ah,004h,004h,0ffh,015h,004h,0ffh,008h,005h,02ah,02ah	; 91d7  ....**........**
	defb 056h,0ffh,010h,01ch,0ffh,015h,008h,0ffh,004h,004h,008h,008h,004h,004h,0ffh,02ah	; 91e7  V..............*
	defb 007h,0ffh,017h,004h,03fh	; 91f7

; ----------------------------------------------------------------------
; DATOS columnas_nivel_2: Que trozo va en cada una de las 480 columnas; FF,
;   trozo y cuantas veces
;   0x91fc..0x929d  (161 bytes)
DATA_columnas_nivel_2:
	defb 0ffh,000h,00eh,001h,0ffh,000h,006h,0ffh,002h,003h,0ffh,003h,025h,0ffh,004h,003h	; 91fc  ............%...
	defb 0ffh,005h,00eh,006h,006h,0ffh,007h,003h,0ffh,008h,003h,009h,009h,0ffh,00ah,012h	; 920c  ................
	defb 0ffh,00bh,004h,0ffh,00ch,005h,0ffh,009h,004h,0ffh,00ch,005h,00bh,00bh,00dh,00dh	; 921c  ................
	defb 00eh,0ffh,00fh,004h,0ffh,010h,004h,0ffh,00fh,005h,0ffh,011h,004h,0ffh,012h,01eh	; 922c  ................
	defb 0ffh,013h,003h,014h,0ffh,015h,00ch,0ffh,016h,01ah,0ffh,017h,004h,0ffh,018h,008h	; 923c  ................
	defb 0ffh,019h,004h,0ffh,01ah,008h,0ffh,01bh,022h,0ffh,01ch,008h,0ffh,01bh,01dh,0ffh	; 924c  ........".......
	defb 01dh,004h,0ffh,01bh,00fh,0ffh,01eh,003h,0ffh,01fh,003h,0ffh,01bh,003h,0ffh,020h	; 925c  ............... 
	defb 003h,0ffh,021h,003h,022h,022h,023h,0ffh,024h,019h,0ffh,01dh,003h,0ffh,01bh,005h	; 926c  ..!.""#.$.......
	defb 0ffh,025h,009h,0ffh,01bh,016h,0ffh,026h,009h,01bh,01bh,0ffh,027h,009h,0ffh,028h	; 927c  .%.....&....'..(
	defb 003h,0ffh,026h,003h,0ffh,029h,007h,0ffh,02ah,003h,02bh,0ffh,02ch,006h,0ffh,02dh	; 928c  ..&..)..*.+.,..-
	defb 017h	; 929c

; ----------------------------------------------------------------------
; DATOS trozos_nivel_2: 46 trozos de columna de 11 bytes: 44 letras de dos
;   bits. 5x repite la letra x
;   0x929d..0x9421  (388 bytes)
DATA_trozos_nivel_2:
	defb 053h,002h,0ech,00eh,053h,009h,0eeh,0aeh,053h,009h,0ech,00eh,0ffh,0fah,0b0h,050h	; 929d  S...S...S......P
	defb 003h,003h,053h,002h,0ech,00eh,0ffh,0fah,0b0h,000h,03ah,0ebh,003h,0f0h,050h,009h	; 92ad  ..S.......:...P.
	defb 003h,0f0h,050h,004h,00fh,0f0h,000h,03ah,0abh,003h,053h,006h,0f0h,000h,03ah,0abh	; 92bd  ..P....:..S...:.
	defb 003h,053h,003h,0f0h,050h,004h,03fh,0ffh,003h,053h,003h,0f0h,03fh,053h,005h,003h	; 92cd  .S..P.?..S..?S..
	defb 053h,003h,0f0h,03fh,0ffh,0c0h,050h,002h,003h,003h,0f0h,050h,003h,003h,0ffh,0c0h	; 92dd  S..?..P....P....
	defb 050h,002h,003h,003h,0bbh,003h,052h,002h,0abh,0ffh,0c0h,050h,002h,003h,003h,0b0h	; 92ed  P.....R....P....
	defb 050h,003h,006h,0bfh,0c0h,050h,002h,003h,003h,0abh,003h,052h,003h,0bfh,0c0h,000h	; 92fd  P....P.....R....
	defb 003h,0ffh,003h,0b0h,050h,003h,006h,0bfh,0c0h,000h,003h,0ffh,003h,0b0h,050h,003h	; 930d  ....P.........P.
	defb 006h,0bfh,0c0h,000h,003h,0fch,003h,0bfh,053h,002h,0f0h,03eh,0bfh,0c0h,000h,003h	; 931d  ........S..>....
	defb 0fch,003h,0bfh,003h,053h,002h,0feh,0bfh,0c0h,000h,003h,0ach,003h,0b0h,050h,003h	; 932d  ....S.........P.
	defb 003h,0bfh,0c0h,000h,003h,0fch,003h,0b0h,00fh,0ffh,0fch,003h,0bfh,0c0h,000h,003h	; 933d  ................
	defb 0ach,003h,0b0h,00eh,080h,0ach,003h,0bfh,0c0h,000h,003h,0fch,003h,0b0h,00eh,080h	; 934d  ................
	defb 0ach,003h,0bfh,0c0h,050h,003h,003h,0b0h,00eh,080h,0ach,003h,0bfh,0c0h,050h,002h	; 935d  ....P.........P.
	defb 0fch,003h,0b0h,050h,003h,003h,0bfh,0c0h,050h,002h,0f8h,002h,0b0h,03eh,0ffh,0ebh	; 936d  ...P....P....>..
	defb 0ffh,0beh,0fbh,0c0h,0ffh,0fch,003h,0b0h,03ah,0fbh,0feh,0fah,052h,002h,0c0h,050h	; 937d  ........:...R..P
	defb 002h,003h,0b0h,03ah,0fah,0aah,0fah,052h,002h,0c0h,053h,003h,0b0h,050h,009h,00eh	; 938d  ...:...R..S..P..
	defb 0b0h,050h,003h,00eh,0beh,0b0h,050h,003h,00eh,0b0h,02bh,053h,002h,0afh,0ffh,0afh	; 939d  .P....P...+S....
	defb 0ffh,0afh,0ffh,0afh,0b0h,050h,007h,003h,0b0h,00eh,0bfh,053h,008h,0b0h,00eh,0b0h	; 93ad  .....P.....S....
	defb 03fh,053h,007h,0b0h,00eh,0b0h,03ch,050h,006h,003h,0b0h,00eh,0b0h,03ch,050h,008h	; 93bd  ?S....<P.....<P.
	defb 00eh,0b0h,03ch,050h,008h,03fh,0b0h,03ch,050h,008h,01fh,0e0h,050h,007h,02ah,000h	; 93cd  ..<P.?.<P...P.*.
	defb 00bh,0e0h,050h,002h,00ah,080h,050h,005h,00bh,0e0h,050h,006h,02ah,050h,002h,00bh	; 93dd  ..P...P...P.*P..
	defb 0e0h,050h,002h,00ah,052h,006h,0abh,0e0h,050h,002h,00bh,080h,053h,002h,0feh,0c0h	; 93ed  .P..R...P...S...
	defb 0efh,0ffh,0e0h,050h,004h,053h,002h,0feh,0c0h,0efh,0ffh,0f0h,050h,002h,00fh,053h	; 93fd  ...P.S......P..S
	defb 003h,0feh,0c0h,0efh,053h,004h,00fh,053h,003h,0feh,0c0h,0efh,053h,008h,0feh,0c0h	; 940d  ....S..S....S...
	defb 0efh,0ffh,050h,000h	; 941d

; ----------------------------------------------------------------------
; DATOS enemigos_nivel_2: 97, en cuatro listas: fila, columna, tipo y golpes
;   con manera de moverse; FF, valor y cuantos
;   0x9421..0x952b  (266 bytes)
DATA_enemigos_nivel_2:
	defb 061h,0ffh,01fh,004h,01bh,022h,005h,009h,00dh,01bh,022h,01bh,022h,01bh,022h,01bh	; 9421  a...."....".".".
	defb 022h,01dh,004h,008h,00ch,010h,028h,00ah,008h,00ch,01fh,006h,00eh,004h,010h,01ch	; 9431  ".....(.........
	defb 028h,009h,01ch,01fh,002h,004h,00fh,011h,027h,029h,008h,00bh,00eh,011h,014h,017h	; 9441  (.......')......
	defb 01ah,01dh,020h,023h,026h,014h,016h,005h,008h,00bh,00eh,011h,014h,017h,01ah,01dh	; 9451  .. #&...........
	defb 020h,023h,026h,026h,028h,026h,028h,0ffh,00ah,006h,002h,004h,006h,008h,00ah,01ch	; 9461   #&&(&(.........
	defb 00ch,01ah,00eh,018h,010h,016h,012h,014h,008h,00ch,00ah,0ffh,00ch,003h,032h,038h	; 9471  ..............28
	defb 03eh,044h,0aeh,0aeh,0ffh,0b8h,003h,0c0h,0c0h,0ceh,0ceh,0dch,0dch,0eah,0eah,00eh	; 9481  >D..............
	defb 0ffh,032h,004h,044h,04ah,0ffh,04eh,003h,052h,052h,056h,056h,05ah,05ch,066h,098h	; 9491  .2.DJ.N.RRVVZ\f.
	defb 0aah,0ffh,0aeh,004h,0b6h,0b6h,0ffh,01eh,00bh,062h,062h,0ffh,08ch,00ch,09ch,09ch	; 94a1  .........bb.....
	defb 0aeh,0aeh,0b8h,0c0h,0c8h,0d0h,0d8h,0e0h,010h,014h,018h,01ch,020h,020h,024h,024h	; 94b1  ............  $$
	defb 028h,028h,02ch,02ch,030h,034h,05ah,05ah,05eh,086h,08ah,08eh,0ffh,04ch,004h,050h	; 94c1  ((,,04ZZ^....L.P
	defb 050h,0ffh,020h,00bh,0ffh,051h,005h,089h,0ffh,08dh,003h,089h,0ffh,08dh,004h,089h	; 94d1  P. ..Q..........
	defb 089h,051h,089h,089h,0ffh,079h,006h,0ffh,00ah,00bh,08ah,08ah,0ffh,00ah,00ch,0ffh	; 94e1  .Q...y..........
	defb 07ah,004h,0ffh,052h,006h,0ffh,023h,011h,0ffh,073h,003h,0ffh,004h,004h,008h,008h	; 94f1  z..R..#..s......
	defb 0ffh,019h,00bh,0ffh,008h,005h,04dh,01bh,01dh,01dh,04bh,0ffh,01dh,004h,04bh,04bh	; 9501  ......M...K...KK
	defb 006h,01bh,01bh,0ffh,02ah,006h,0ffh,012h,00bh,04bh,04bh,0ffh,011h,00ch,0ffh,02ah	; 9511  ....*....KK....*
	defb 004h,0ffh,008h,006h,0ffh,019h,011h,0ffh,03eh,003h	; 9521  ........>.

; ----------------------------------------------------------------------
; DATOS columnas_nivel_3: Que trozo va en cada una de las 480 columnas; FF,
;   trozo y cuantas veces
;   0x952b..0x95f9  (206 bytes)
DATA_columnas_nivel_3:
	defb 0ffh,000h,00eh,001h,0ffh,000h,007h,0ffh,002h,012h,0ffh,003h,003h,0ffh,004h,007h	; 952b  ................
	defb 0ffh,005h,007h,006h,006h,0ffh,003h,007h,0ffh,007h,00bh,0ffh,003h,00bh,008h,008h	; 953b  ................
	defb 0ffh,009h,008h,00ah,0ffh,00bh,003h,0ffh,00ch,004h,0ffh,00dh,00bh,00ch,0ffh,00eh	; 954b  ................
	defb 006h,0ffh,00fh,009h,0ffh,00eh,007h,0ffh,010h,003h,0ffh,003h,004h,011h,0ffh,012h	; 955b  ................
	defb 003h,0ffh,013h,008h,0ffh,003h,004h,0ffh,004h,007h,0ffh,005h,007h,006h,006h,003h	; 956b  ................
	defb 003h,014h,0ffh,015h,018h,016h,017h,018h,019h,016h,0ffh,01ah,004h,01bh,01bh,0ffh	; 957b  ................
	defb 01ch,00eh,0ffh,01dh,003h,0ffh,01ch,01eh,0ffh,01eh,006h,0ffh,01ch,004h,0ffh,01dh	; 958b  ................
	defb 003h,0ffh,01ch,013h,0ffh,01fh,006h,0ffh,01ch,011h,020h,020h,021h,022h,023h,0ffh	; 959b  ..........  !"#.
	defb 024h,005h,0ffh,025h,003h,0ffh,026h,003h,027h,027h,0ffh,028h,003h,0ffh,025h,003h	; 95ab  $..%..&.''.(..%.
	defb 0ffh,029h,007h,0ffh,02ah,003h,0ffh,025h,003h,0ffh,02bh,008h,0ffh,02ch,005h,02dh	; 95bb  .)..*..%..+..,.-
	defb 02dh,025h,0ffh,02eh,007h,0ffh,02fh,003h,0ffh,029h,00bh,025h,025h,030h,0ffh,031h	; 95cb  -%..../..).%%0.1
	defb 006h,0ffh,032h,003h,0ffh,033h,003h,034h,035h,035h,036h,0ffh,037h,008h,0ffh,038h	; 95db  ..2..3.4556.7..8
	defb 00dh,0ffh,039h,003h,03ah,0ffh,03bh,003h,0ffh,03ch,012h,0ffh,03dh,016h	; 95eb  ..9.:.;..<..=.

; ----------------------------------------------------------------------
; DATOS relleno_95f9: Un byte que no lee nadie
;   0x95f9..0x95fa  (1 bytes)
DATA_relleno_95f9:
	defb 000h	; 95f9

; ----------------------------------------------------------------------
; DATOS trozos_nivel_3: 62 trozos de columna de 11 bytes: 44 letras de dos
;   bits. 5x repite la letra x
;   0x95fa..0x97ed  (499 bytes)
DATA_trozos_nivel_3:
	defb 053h,002h,0ech,00eh,053h,009h,0eeh,0aeh,053h,009h,0ech,00eh,0ffh,0f0h,050h,004h	; 95fa  S...S...S.....P.
	defb 003h,0f0h,050h,009h,003h,0f0h,050h,004h,0ech,050h,004h,003h,0eah,0ech,050h,003h	; 960a  ..P...P..P....P.
	defb 0ech,050h,004h,003h,0eah,0ech,050h,008h,003h,0f0h,050h,007h,0b8h,000h,003h,0f0h	; 961a  .P....P...P.....
	defb 050h,005h,0ech,050h,003h,003h,0eah,0ebh,0bch,050h,003h,0ech,050h,003h,003h,0f0h	; 962a  P..P.....P..P...
	defb 03fh,0fch,050h,003h,0ech,050h,003h,003h,0f0h,03fh,0fch,050h,007h,003h,0f0h,03fh	; 963a  ?.P..P...?.P...?
	defb 0ffh,0bbh,050h,006h,003h,0f0h,03fh,0ffh,0bbh,050h,004h,0b8h,000h,003h,0f0h,03fh	; 964a  ..P...?..P.....?
	defb 050h,008h,003h,0f0h,03fh,050h,006h,002h,0e0h,003h,0f0h,03fh,053h,002h,0c0h,050h	; 965a  P...?P.....?S..P
	defb 005h,003h,053h,004h,0c0h,050h,005h,003h,053h,004h,0c0h,000h,00eh,0c0h,050h,002h	; 966a  ..S..P..S.....P.
	defb 003h,0f0h,050h,005h,00eh,0c0h,050h,002h,003h,0f0h,050h,004h,00fh,053h,005h,0f0h	; 967a  ..P...P...P..S..
	defb 050h,004h,007h,053h,005h,0f0h,050h,004h,007h,053h,003h,0c0h,003h,0f0h,050h,004h	; 968a  P..S..P..S....P.
	defb 007h,053h,002h,0fch,000h,003h,0f0h,050h,004h,007h,053h,002h,0c0h,000h,003h,0f0h	; 969a  .S.....P..S.....
	defb 050h,004h,007h,053h,002h,0c3h,0c0h,003h,0f0h,000h,002h,0a0h,000h,007h,053h,003h	; 96aa  P..S..........S.
	defb 0c0h,003h,0f0h,000h,002h,0a0h,000h,007h,053h,002h,000h,0c0h,003h,0f0h,050h,004h	; 96ba  ........S.....P.
	defb 007h,053h,002h,000h,0c0h,003h,0f0h,050h,004h,007h,053h,002h,050h,002h,003h,0f0h	; 96ca  .S.....P..S.P...
	defb 050h,002h,00ah,080h,007h,053h,002h,000h,0c0h,003h,0f0h,02ah,050h,003h,007h,053h	; 96da  P....S.....*P..S
	defb 002h,000h,0c0h,003h,0f0h,050h,004h,007h,0ffh,0bfh,000h,053h,002h,0f0h,050h,004h	; 96ea  .....P.....S..P.
	defb 007h,0ffh,0bfh,000h,0ffh,00fh,0ffh,050h,004h,00fh,0ffh,0bfh,000h,0ffh,00fh,0ffh	; 96fa  .......P........
	defb 050h,004h,00fh,0ffh,0bfh,000h,0fch,007h,0ffh,050h,004h,00fh,0c0h,03fh,000h,0fch	; 970a  P........P...?..
	defb 007h,0ffh,050h,004h,00fh,0c0h,050h,003h,007h,0ffh,050h,004h,00fh,0c0h,03fh,0c3h	; 971a  ..P...P...P...?.
	defb 0fch,007h,0ffh,050h,004h,00fh,0c0h,03fh,0c3h,053h,003h,050h,004h,00fh,0c0h,03fh	; 972a  ...P...?.S.P...?
	defb 0c3h,0ffh,007h,0ffh,050h,004h,00fh,0c0h,03fh,0c0h,03ch,007h,0ffh,050h,004h,00fh	; 973a  ....P...?.<..P..
	defb 0c0h,03fh,0ffh,0fch,007h,0ffh,050h,004h,00fh,0ffh,0c0h,03fh,053h,003h,050h,004h	; 974a  .?....P....?S.P.
	defb 00fh,0ffh,0c0h,03fh,0ffh,007h,0ffh,050h,004h,00fh,050h,004h,007h,0ffh,050h,004h	; 975a  ...?...P..P...P.
	defb 00fh,0c0h,03fh,0f0h,0fch,007h,0ffh,050h,004h,00fh,0c0h,03fh,0c0h,000h,007h,0ffh	; 976a  ..?....P...?....
	defb 050h,004h,00fh,0c0h,050h,003h,00fh,0ffh,050h,004h,00fh,053h,002h,0c0h,03ch,003h	; 977a  P...P...P..S..<.
	defb 0ffh,050h,004h,00fh,0ffh,0c0h,000h,03fh,003h,0ffh,050h,004h,00fh,0ffh,0c0h,03fh	; 978a  .P.....?..P....?
	defb 0ffh,003h,0ffh,050h,004h,00fh,0ffh,0c0h,003h,0ffh,003h,0ffh,050h,004h,00ch,050h	; 979a  ...P........P..P
	defb 004h,003h,0ffh,050h,004h,00fh,0c0h,000h,003h,0bbh,003h,0ffh,050h,004h,00fh,0c0h	; 97aa  ...P........P...
	defb 03bh,0c3h,0bbh,003h,0ffh,050h,004h,00fh,0c0h,03bh,0c0h,03ch,003h,0ffh,050h,008h	; 97ba  ;....P...;.<..P.
	defb 03ch,003h,0ffh,050h,004h,00fh,053h,003h,0fch,003h,0ffh,050h,004h,00fh,053h,002h	; 97ca  <..P..S....P..S.
	defb 0c0h,000h,003h,0ffh,050h,004h,00fh,0ffh,0feh,0c0h,0efh,053h,008h,0feh,0c0h,0efh	; 97da  ....P......S....
	defb 0ffh,050h,000h	; 97ea

; ----------------------------------------------------------------------
; DATOS enemigos_nivel_3: 107, en cuatro listas: fila, columna, tipo y golpes
;   con manera de moverse; FF, valor y cuantos
;   0x97ed..0x9951  (356 bytes)
DATA_enemigos_nivel_3:
	defb 06bh,019h,01fh,025h,004h,00ah,010h,016h,01ch,022h,028h,002h,011h,014h,01dh,020h	; 97ed  k..%....."(.... 
	defb 023h,01ah,01dh,020h,029h,00ah,00eh,029h,005h,009h,00dh,011h,025h,027h,029h,021h	; 97fd  #.. )..)....%')!
	defb 025h,027h,029h,004h,007h,0ffh,021h,004h,004h,008h,00ch,010h,021h,007h,00bh,00fh	; 980d  %')...!.....!...
	defb 013h,025h,027h,029h,007h,00bh,00fh,025h,027h,029h,028h,020h,022h,020h,022h,028h	; 981d  .%')...%')( " "(
	defb 00eh,011h,014h,028h,028h,018h,01ah,01ch,01eh,020h,009h,00dh,011h,029h,029h,021h	; 982d  ...((.... ...))!
	defb 017h,019h,01bh,01dh,01fh,029h,021h,01bh,029h,009h,00dh,011h,014h,0ffh,021h,004h	; 983d  .....)!.).....!.
	defb 0ffh,022h,005h,0ffh,021h,004h,023h,0ffh,032h,003h,0ffh,09ch,007h,0ffh,0c4h,006h	; 984d  ."..!.#.2.......
	defb 0ffh,01ch,003h,058h,05ah,05ah,05ch,0ffh,08ah,004h,0ffh,09ch,003h,0a0h,0ffh,0a4h	; 985d  ...XZZ\.........
	defb 003h,0aah,0aah,0bch,0c4h,0cch,0d4h,0ffh,0dah,004h,0dch,0ffh,026h,004h,0ffh,074h	; 986d  ............&..t
	defb 003h,0ffh,07ah,006h,082h,08ah,08ah,08eh,08eh,0a2h,0ffh,0beh,003h,0d8h,0dch,0ffh	; 987d  ..z.............
	defb 0e2h,005h,0ffh,010h,003h,022h,026h,030h,0ffh,032h,006h,034h,04ah,04eh,0ffh,060h	; 988d  ....."&0.2.4JN.`
	defb 003h,08eh,038h,03ch,040h,044h,0e2h,0e6h,0eah,0eeh,0f2h,098h,09ch,0a0h,0a4h,09eh	; 989d  ..8<@D..........
	defb 0ffh,050h,003h,0ffh,000h,007h,04ch,008h,008h,0ffh,020h,003h,0ffh,08dh,003h,011h	; 98ad  .P....L... .....
	defb 051h,051h,011h,0ffh,009h,004h,0ffh,04dh,003h,069h,0ffh,07dh,003h,051h,051h,0ffh	; 98bd  QQ.....M.i.}.QQ.
	defb 04dh,004h,0ffh,001h,004h,04dh,0ffh,08eh,004h,0ffh,07eh,003h,0ffh,002h,003h,0ffh	; 98cd  M....M....~.....
	defb 04eh,003h,06ah,0ffh,07ah,004h,06ah,0ffh,012h,005h,0ffh,07ah,005h,0ffh,00bh,003h	; 98dd  N.j.z.j....z....
	defb 04fh,04fh,0ffh,07bh,006h,013h,07bh,013h,013h,0ffh,08fh,003h,013h,0ffh,0abh,004h	; 98ed  OO.{..{.........
	defb 0ffh,0aah,009h,0a9h,0ffh,008h,003h,0ffh,04dh,007h,024h,0ffh,013h,003h,01bh,01bh	; 98fd  ........M.$.....
	defb 0ffh,01dh,003h,06ah,008h,008h,06ah,0ffh,013h,004h,0ffh,024h,003h,03eh,0ffh,03fh	; 990d  ...j..j....$.>.?
	defb 003h,008h,008h,0ffh,024h,004h,0ffh,04dh,004h,024h,0ffh,01dh,004h,0ffh,03fh,003h	; 991d  ....$..M.$....?.
	defb 0ffh,04dh,003h,0ffh,024h,003h,03eh,0ffh,02ah,004h,03eh,0ffh,06ah,005h,0ffh,02ah	; 992d  .M..$.>.*.>.j..*
	defb 005h,0ffh,013h,003h,024h,024h,0ffh,02ah,006h,06ah,02ah,06ah,06ah,0ffh,01dh,003h	; 993d  ....$$.*.j*jj...
	defb 06ah,0ffh,000h,00eh	; 994d

; ----------------------------------------------------------------------
; DATOS columnas_nivel_4: Que trozo va en cada una de las 480 columnas; FF,
;   trozo y cuantas veces
;   0x9951..0x99eb  (154 bytes)
DATA_columnas_nivel_4:
	defb 0ffh,000h,00eh,001h,0ffh,000h,007h,0ffh,002h,003h,0ffh,003h,00ah,004h,004h,0ffh	; 9951  ................
	defb 005h,018h,0ffh,006h,003h,0ffh,007h,003h,0ffh,008h,00bh,009h,009h,0ffh,00ah,003h	; 9961  ................
	defb 0ffh,00bh,003h,00ch,00ch,0ffh,00dh,026h,0ffh,00eh,003h,0ffh,00fh,01fh,0ffh,010h	; 9971  .......&........
	defb 013h,011h,012h,013h,013h,0ffh,014h,004h,0ffh,015h,003h,016h,017h,018h,0ffh,019h	; 9981  ................
	defb 003h,0ffh,01ah,004h,0ffh,01bh,003h,0ffh,01ch,003h,0ffh,01dh,003h,0ffh,01eh,003h	; 9991  ................
	defb 0ffh,01fh,003h,0ffh,020h,003h,0ffh,021h,004h,0ffh,022h,004h,023h,024h,025h,026h	; 99a1  .... ..!..".#$%&
	defb 027h,028h,028h,027h,029h,02ah,02bh,02ch,0ffh,02dh,004h,0ffh,02eh,05ah,02fh,02fh	; 99b1  '((')*+,.-...Z//
	defb 030h,031h,032h,032h,0ffh,033h,003h,032h,032h,031h,030h,02fh,02fh,0ffh,02eh,01ch	; 99c1  0122.3.2210//...
	defb 0ffh,034h,003h,035h,035h,0ffh,036h,003h,0ffh,037h,01bh,0ffh,038h,00ah,0ffh,037h	; 99d1  .4.55.6..7..8..7
	defb 013h,0ffh,039h,00eh,0ffh,03ah,005h,0ffh,03bh,016h	; 99e1  ..9..:..;.

; ----------------------------------------------------------------------
; DATOS trozos_nivel_4: 60 trozos de columna de 11 bytes: 44 letras de dos
;   bits. 5x repite la letra x
;   0x99eb..0x9c27  (572 bytes)
DATA_trozos_nivel_4:
	defb 053h,002h,0ech,00eh,053h,009h,0eeh,0aeh,053h,009h,0ech,00eh,053h,002h,0c0h,050h	; 99eb  S...S...S...S..P
	defb 003h,003h,053h,002h,0ech,00eh,053h,002h,0c0h,000h,03ah,00bh,003h,053h,002h,0ech	; 99fb  ..S...S...:..S..
	defb 00eh,053h,002h,0c0h,000h,03fh,0c3h,003h,053h,002h,0ech,00eh,053h,002h,0ebh,0abh	; 9a0b  .S...?..S...S...
	defb 0aeh,0abh,003h,0f0h,050h,008h,003h,003h,0f0h,050h,004h,00ah,0bfh,0ffh,0a8h,003h	; 9a1b  ....P....P......
	defb 003h,0f0h,050h,004h,00eh,0c0h,000h,0ech,003h,003h,053h,006h,0c0h,000h,0fch,003h	; 9a2b  ..P.......S.....
	defb 003h,0fah,052h,002h,0b0h,050h,004h,0fch,003h,003h,0fbh,0bbh,0bbh,0b0h,03fh,053h	; 9a3b  ..R..P........?S
	defb 003h,0fch,003h,003h,053h,003h,0f0h,03fh,0ffh,0c0h,050h,002h,003h,003h,0b0h,050h	; 9a4b  ....S..?..P....P
	defb 003h,007h,0ffh,0c0h,050h,002h,003h,003h,0f0h,050h,003h,007h,0ffh,0c0h,000h,003h	; 9a5b  ....P....P......
	defb 0ffh,003h,0f0h,050h,003h,007h,0ffh,0c0h,000h,003h,0ach,003h,0f0h,050h,003h,007h	; 9a6b  ...P.........P..
	defb 0ffh,0c0h,050h,002h,0fch,003h,0f0h,00eh,0aah,0ebh,0bfh,0ffh,0c0h,050h,002h,0fch	; 9a7b  ..P..........P..
	defb 003h,0f0h,00fh,053h,002h,0bfh,0ffh,0c0h,050h,002h,0fch,00bh,0f0h,00fh,053h,002h	; 9a8b  ...S....P.....S.
	defb 0bfh,0ffh,0eah,080h,0aah,0fch,00bh,0f0h,050h,003h,00fh,053h,002h,0c0h,0ffh,0fch	; 9a9b  ........P..S....
	defb 00fh,0fah,052h,002h,0a8h,00fh,053h,002h,0c0h,0ffh,0fch,00fh,0f0h,03fh,050h,002h	; 9aab  ..R...S......?P.
	defb 00fh,053h,002h,0c0h,0ffh,0fch,00fh,0f0h,03fh,050h,002h,00fh,0fbh,0c0h,050h,002h	; 9abb  .S......?P....P.
	defb 0fch,00fh,0f0h,03fh,050h,002h,00fh,0fbh,0c0h,050h,002h,0fch,003h,0f0h,03fh,003h	; 9acb  ...?P....P....?.
	defb 053h,002h,0efh,0c0h,050h,002h,0fch,003h,0f0h,03fh,003h,0f0h,03fh,0ffh,0c0h,050h	; 9adb  S...P....?..?..P
	defb 002h,0fch,003h,0f0h,03fh,003h,0fch,003h,0ffh,0c0h,050h,002h,0fch,003h,0f0h,03fh	; 9aeb  ....?.....P....?
	defb 000h,0ffh,003h,0ffh,0c0h,050h,002h,0fch,003h,0f0h,003h,0c0h,03fh,003h,0ffh,0c0h	; 9afb  .....P......?...
	defb 050h,002h,0fch,003h,0f0h,000h,0f0h,03fh,003h,0ffh,0c0h,050h,002h,0fch,003h,0f0h	; 9b0b  P......?...P....
	defb 050h,002h,03fh,003h,0ffh,0c0h,050h,002h,0fch,003h,0f0h,00eh,0aah,0abh,003h,0ffh	; 9b1b  P.?...P.........
	defb 0c0h,050h,002h,0fch,003h,0f0h,050h,003h,003h,0ffh,0c0h,050h,002h,0fch,003h,0f0h	; 9b2b  .P....P....P....
	defb 03fh,053h,004h,0feh,0c0h,0efh,0fch,003h,0f0h,03fh,0aah,082h,0abh,0ffh,0feh,0c0h	; 9b3b  ?S.......?......
	defb 0efh,0fch,003h,0f0h,03fh,0a8h,000h,02bh,0ffh,0feh,0c0h,0efh,0fch,003h,0f0h,03fh	; 9b4b  ....?..+.......?
	defb 0a0h,000h,00bh,0ffh,0feh,0c0h,0efh,0fch,003h,0f0h,03fh,080h,000h,003h,0ffh,0feh	; 9b5b  ..........?.....
	defb 0c0h,0efh,0fch,003h,0f0h,03fh,080h,050h,007h,003h,0f0h,03fh,000h,028h,050h,006h	; 9b6b  .....?.P...?.(P.
	defb 003h,0f0h,03fh,080h,000h,003h,0ffh,0feh,0c0h,0efh,053h,002h,0f0h,03fh,0a0h,000h	; 9b7b  ..?.......S..?..
	defb 00bh,0ffh,0feh,0c0h,0efh,053h,002h,0f0h,03fh,0a8h,000h,02bh,0ffh,0feh,0c0h,0efh	; 9b8b  .....S..?..+....
	defb 053h,002h,0f0h,03fh,0aah,082h,0abh,0ffh,0feh,0c0h,0efh,053h,002h,0f0h,03fh,053h	; 9b9b  S..?.......S..?S
	defb 004h,0feh,0c0h,0efh,053h,002h,0e0h,02ch,050h,008h,00eh,0f0h,03ch,050h,005h,003h	; 9bab  ....S..,P...<P..
	defb 0ffh,0f0h,00fh,0f0h,03ch,050h,005h,003h,050h,002h,00fh,0f0h,03fh,053h,006h,050h	; 9bbb  ....<P..P...?S.P
	defb 002h,00fh,0f0h,03eh,0bah,0ebh,0aeh,0bah,0ebh,0aeh,0bfh,0f0h,00fh,0f0h,050h,009h	; 9bcb  ...>..........P.
	defb 00fh,0f0h,03eh,052h,008h,0bfh,0f0h,03fh,053h,003h,0f0h,050h,004h,01fh,0f0h,050h	; 9bdb  ..>R...?S..P...P
	defb 002h,03fh,0f0h,050h,005h,01fh,0f0h,050h,002h,03fh,0f0h,03ah,0ach,050h,003h,01fh	; 9beb  .?.P...P.?.:.P..
	defb 0f0h,050h,002h,03eh,0f0h,03fh,0ffh,0b0h,050h,002h,0efh,0f0h,050h,002h,03fh,0f0h	; 9bfb  .P.>.?..P...P.?.
	defb 03fh,0ffh,0feh,0c0h,0efh,0ffh,0f0h,050h,004h,03fh,0ffh,0feh,0c0h,0efh,0ffh,0feh	; 9c0b  ?......P.?......
	defb 0fbh,0efh,0beh,0fbh,053h,002h,0feh,0c0h,0efh,0ffh,050h,000h	; 9c1b  ....S.....P.

; ----------------------------------------------------------------------
; DATOS enemigos_nivel_4: 141, en cuatro listas: fila, columna, tipo y golpes
;   con manera de moverse; FF, valor y cuantos
;   0x9c27..0x9dcc  (421 bytes)
DATA_enemigos_nivel_4:
	defb 08dh,0ffh,01fh,004h,025h,01ah,01dh,004h,007h,010h,013h,01ah,01dh,01ah,01dh,01ah	; 9c27  ....%...........
	defb 01dh,01bh,022h,005h,009h,00dh,01bh,022h,01bh,022h,01bh,022h,01bh,022h,004h,006h	; 9c37  .."...."."."."..
	defb 008h,00ah,00ch,004h,00eh,00ch,00ah,008h,006h,004h,019h,01bh,01dh,01fh,021h,028h	; 9c47  ..............!(
	defb 00ah,008h,00ch,01ch,01fh,006h,00eh,004h,010h,01ch,01fh,028h,003h,00eh,01ch,01fh	; 9c57  ...........(....
	defb 00fh,011h,01ch,01fh,01ch,01fh,002h,004h,027h,029h,008h,00bh,00eh,011h,014h,017h	; 9c67  ........')......
	defb 01ah,01dh,020h,023h,026h,0ffh,007h,004h,014h,016h,0ffh,007h,004h,008h,00eh,014h	; 9c77  .. #&...........
	defb 019h,01fh,025h,020h,022h,024h,026h,028h,020h,022h,024h,026h,028h,008h,00bh,00eh	; 9c87  ..% "$&( "$&(...
	defb 011h,01eh,020h,022h,024h,026h,01eh,020h,022h,024h,026h,01eh,020h,062h,024h,026h	; 9c97  .. "$&. "$&. b$&
	defb 01eh,020h,022h,024h,026h,01eh,020h,022h,024h,026h,006h,032h,038h,03eh,044h,046h	; 9ca7  . "$&. "$&.28>DF
	defb 088h,088h,0ffh,08ch,004h,08eh,08eh,094h,094h,09ah,09ah,0b2h,0b2h,0ffh,0b8h,003h	; 9cb7  ................
	defb 0c0h,0c0h,0ceh,0ceh,0dch,0dch,0eah,0eah,0fah,0feh,002h,006h,00ah,00eh,00eh,012h	; 9cc7  ................
	defb 016h,01ah,01eh,022h,0ffh,030h,005h,044h,04ah,0ffh,04eh,004h,052h,052h,056h,056h	; 9cd7  ...".0.DJ.N.RRVV
	defb 05ah,05ah,05ch,07ch,08ah,088h,088h,092h,092h,098h,098h,0aah,0aah,0aeh,0aeh,0b6h	; 9ce7  ZZ\|............
	defb 0b6h,0ffh,01eh,00bh,056h,05ah,05eh,0ffh,062h,003h,066h,06ah,06eh,072h,0ffh,08ch	; 9cf7  ....VZ^.b.fjnr..
	defb 006h,0ffh,09ch,005h,0ffh,0aeh,005h,0ffh,0e8h,004h,0ffh,034h,005h,0ffh,038h,005h	; 9d07  ...........4..8.
	defb 0ffh,03ch,005h,0ffh,040h,005h,0ffh,044h,005h,04ah,0ffh,04ch,004h,068h,050h,050h	; 9d17  .<..@..D.J.L.hPP
	defb 0ffh,08ch,004h,0ffh,050h,006h,0ffh,08ch,00fh,0ffh,08dh,003h,001h,0ffh,08dh,00bh	; 9d27  ....P...........
	defb 001h,0ffh,08dh,003h,001h,001h,0ffh,08dh,004h,0ffh,001h,003h,051h,051h,001h,001h	; 9d37  ............QQ..
	defb 079h,079h,001h,08dh,001h,001h,0ffh,079h,004h,0ffh,00ah,00fh,002h,002h,0ffh,00ah	; 9d47  yy.....y........
	defb 004h,0ffh,012h,006h,0ffh,07ah,00ah,0ffh,052h,004h,0afh,0a3h,0b7h,0a3h,0afh,09fh	; 9d57  .....z..R.......
	defb 0ffh,093h,003h,09fh,0b7h,093h,09bh,093h,0b7h,09fh,0ffh,093h,003h,09fh,0afh,0a3h	; 9d67  ................
	defb 0b7h,0a3h,0afh,08fh,0ffh,004h,004h,03eh,008h,008h,0ffh,04dh,004h,0ffh,008h,006h	; 9d77  .......>...M....
	defb 0ffh,01dh,012h,04dh,0ffh,01dh,00bh,04dh,0ffh,01dh,003h,04dh,04dh,0ffh,01dh,004h	; 9d87  ...M...M...MM...
	defb 0ffh,04dh,003h,008h,008h,04dh,04dh,02ah,02ah,04dh,01dh,04dh,04dh,0ffh,02ah,004h	; 9d97  .M...MM**M.MM.*.
	defb 0ffh,013h,00fh,04dh,04dh,0ffh,013h,004h,0ffh,06ah,006h,0ffh,02ah,00ah,0ffh,008h	; 9da7  ...MM....j..*...
	defb 004h,0ffh,02bh,006h,0ffh,01dh,003h,02bh,02bh,01dh,01fh,01dh,02bh,02bh,0ffh,01dh	; 9db7  ..+....++...++..
	defb 003h,0ffh,02bh,006h,01dh	; 9dc7

; ----------------------------------------------------------------------
; DATOS columnas_nivel_5: Que trozo va en cada una de las 480 columnas; FF,
;   trozo y cuantas veces
;   0x9dcc..0x9ef5  (297 bytes)
DATA_columnas_nivel_5:
	defb 000h,000h,001h,002h,003h,004h,005h,006h,007h,008h,009h,00ah,00bh,00ch,00dh,00eh	; 9dcc  ................
	defb 00fh,010h,011h,012h,0ffh,013h,00dh,0ffh,014h,003h,0ffh,015h,003h,0ffh,016h,004h	; 9ddc  ................
	defb 0ffh,017h,005h,0ffh,018h,005h,0ffh,019h,00ah,0ffh,01ah,004h,01bh,01ch,01ch,0ffh	; 9dec  ................
	defb 01bh,004h,0ffh,01dh,003h,0ffh,01eh,004h,0ffh,01fh,004h,0ffh,020h,006h,0ffh,021h	; 9dfc  ............ ..!
	defb 00bh,0ffh,022h,006h,0ffh,023h,004h,0ffh,024h,003h,0ffh,025h,003h,026h,027h,027h	; 9e0c  .."..#..$..%.&''
	defb 0ffh,028h,003h,029h,0ffh,02ah,005h,0ffh,02bh,007h,02ch,0ffh,02dh,003h,0ffh,02eh	; 9e1c  .(.).*..+.,.-...
	defb 006h,0ffh,02fh,005h,0ffh,030h,007h,0ffh,031h,003h,0ffh,032h,003h,0ffh,033h,00dh	; 9e2c  ../..0..1..2..3.
	defb 0ffh,034h,005h,0ffh,035h,003h,0ffh,036h,004h,0ffh,037h,003h,0ffh,038h,003h,0ffh	; 9e3c  .4..5..6..7..8..
	defb 039h,006h,0ffh,03ah,003h,0ffh,03bh,003h,0ffh,03ch,008h,0ffh,03dh,003h,0ffh,03eh	; 9e4c  9..:..;..<..=..>
	defb 003h,0ffh,03fh,008h,040h,040h,041h,0ffh,042h,006h,0ffh,043h,003h,0ffh,044h,003h	; 9e5c  ..?.@@A.B..C..D.
	defb 045h,045h,0ffh,046h,003h,047h,047h,0ffh,048h,004h,0ffh,049h,003h,0ffh,04ah,007h	; 9e6c  EE.F.GG.H..I..J.
	defb 04bh,0ffh,04ch,005h,0ffh,04dh,003h,04eh,0ffh,04fh,005h,0ffh,050h,003h,051h,0ffh	; 9e7c  K.L..M.N.O..P.Q.
	defb 052h,005h,0ffh,053h,005h,0ffh,054h,003h,0ffh,055h,00bh,0ffh,056h,004h,0ffh,057h	; 9e8c  R..S..T..U..V..W
	defb 005h,0ffh,058h,004h,0ffh,059h,005h,0ffh,05ah,006h,0ffh,05bh,013h,0ffh,05ch,004h	; 9e9c  ..X..Y..Z..[..\.
	defb 0ffh,05dh,009h,0ffh,05eh,005h,0ffh,05fh,004h,0ffh,060h,007h,0ffh,061h,008h,0ffh	; 9eac  .]..^.._..`..a..
	defb 062h,004h,0ffh,063h,006h,0ffh,064h,003h,065h,0ffh,066h,003h,0ffh,067h,004h,068h	; 9ebc  b..c..d.e.f..g.h
	defb 068h,069h,0ffh,06ah,003h,0ffh,06bh,004h,0ffh,06ch,004h,0ffh,06dh,004h,0ffh,06eh	; 9ecc  hi.j..k..l..m..n
	defb 003h,06fh,0ffh,070h,003h,071h,071h,0ffh,072h,006h,0ffh,073h,010h,0ffh,074h,003h	; 9edc  .o.p.qq.r..s..t.
	defb 0ffh,075h,006h,076h,076h,0ffh,075h,009h,074h	; 9eec  .u.vv.u.t

; ----------------------------------------------------------------------
; DATOS trozos_nivel_5: 119 trozos de columna de 11 bytes: 44 letras de dos
;   bits. 5x repite la letra x
;   0x9ef5..0xa34f  (1114 bytes)
DATA_trozos_nivel_5:
	defb 053h,002h,0ech,00eh,053h,009h,0ech,00eh,053h,002h,0cfh,053h,006h,0ech,00eh,053h	; 9ef5  S...S...S..S...S
	defb 002h,00fh,0ffh,0c3h,053h,004h,0ech,00eh,053h,002h,003h,0f0h,000h,03fh,053h,003h	; 9f05  ....S...S....?S.
	defb 0ech,00eh,053h,002h,0c0h,050h,003h,053h,003h,0ech,00eh,053h,002h,0c0h,000h,0a0h	; 9f15  ..S..P.S...S....
	defb 00fh,053h,003h,0ech,00eh,053h,002h,0f0h,0a0h,0a8h,03fh,053h,003h,0ech,00eh,053h	; 9f25  .S...S....?S...S
	defb 002h,0c0h,0a0h,028h,03fh,053h,003h,0ech,00eh,053h,002h,050h,002h,028h,03fh,053h	; 9f35  ...(?S...S.P.(?S
	defb 003h,0ech,00eh,053h,002h,050h,002h,028h,000h,03fh,053h,002h,0ech,00eh,053h,002h	; 9f45  ...S.P.(.?S...S.
	defb 000h,0a0h,028h,003h,053h,003h,0ech,00eh,053h,002h,0c0h,0a0h,0a8h,03fh,053h,003h	; 9f55  ..(.S...S....?S.
	defb 0ech,00eh,053h,002h,0f0h,000h,0a0h,03fh,053h,003h,0eeh,0aeh,053h,002h,0c0h,050h	; 9f65  ..S....?S...S..P
	defb 002h,03fh,053h,003h,0ech,00eh,053h,002h,00fh,0c0h,000h,00fh,053h,003h,0ech,00eh	; 9f75  .?S...S.....S...
	defb 0ffh,0fch,03fh,0fch,00fh,053h,004h,0ech,00eh,053h,002h,03fh,0fch,053h,005h,0ech	; 9f85  ..?..S...S.?.S..
	defb 00eh,053h,003h,0fch,053h,005h,0ech,00eh,053h,003h,050h,003h,00fh,053h,002h,0ech	; 9f95  .S..S...S.P..S..
	defb 00eh,0ffh,0fch,050h,004h,007h,053h,002h,0ech,00eh,053h,002h,0f0h,050h,003h,03fh	; 9fa5  ...P..S...S..P.?
	defb 053h,002h,0ech,00eh,053h,002h,050h,004h,003h,053h,002h,0ech,00eh,053h,002h,0fah	; 9fb5  S...S.P..S...S..
	defb 0afh,0abh,0fch,003h,0ffh,0f0h,050h,003h,0ffh,0c0h,000h,00fh,0fch,00fh,0fch,050h	; 9fc5  ......P........P
	defb 004h,0ffh,0c0h,000h,00fh,0fch,00fh,0fch,050h,004h,0ffh,050h,002h,03fh,0f0h,00fh	; 9fd5  ........P..P.?..
	defb 0fch,050h,004h,07fh,050h,002h,03fh,0bch,003h,0fch,050h,003h,03fh,0ffh,050h,002h	; 9fe5  .P..P.?...P.?.P.
	defb 03ah,0fch,003h,0fch,050h,003h,03fh,0ffh,050h,002h,03ah,0f0h,00fh,0fch,050h,003h	; 9ff5  :...P.?.P.:...P.
	defb 003h,0ffh,050h,004h,00fh,053h,002h,0f0h,03fh,053h,002h,0aah,0ffh,0ebh,0fch,003h	; a005  ..P..S..?S......
	defb 0c0h,050h,002h,03fh,050h,002h,00fh,0ffh,0f0h,000h,003h,0c0h,050h,002h,0ffh,0c0h	; a015  .P.?P.......P...
	defb 050h,002h,007h,0f0h,000h,0ffh,0f0h,000h,0ffh,0c0h,050h,003h,007h,0ffh,000h,03fh	; a025  P.........P....?
	defb 0f0h,000h,053h,002h,050h,003h,007h,0f0h,000h,00fh,0f0h,000h,003h,0ffh,050h,003h	; a035  ..S.P.........P.
	defb 007h,0fch,000h,003h,0ffh,0f0h,050h,004h,00ah,0abh,0fch,000h,0ffh,0c0h,000h,003h	; a045  ......P.........
	defb 0fch,050h,002h,00eh,0ffh,0fch,000h,0ffh,0c0h,000h,003h,0fch,050h,002h,00fh,053h	; a055  .P..........P..S
	defb 002h,0c0h,00fh,0c0h,03fh,053h,002h,0bfh,0fch,00fh,053h,002h,0c0h,00fh,0c0h,050h	; a065  ....?S....S....P
	defb 002h,00fh,0ffh,0fch,000h,053h,002h,0fch,00fh,0c0h,050h,003h,003h,0ffh,050h,003h	; a075  .....S....P...P.
	defb 0fch,003h,0ffh,0bch,050h,002h,003h,0ffh,050h,003h,0fch,003h,053h,002h,0eah,0b0h	; a085  ....P...P...S...
	defb 000h,07fh,0f0h,050h,002h,0fch,003h,053h,003h,0f0h,003h,0ffh,0f0h,050h,002h,0fch	; a095  ...P...S.....P..
	defb 003h,0ffh,0f0h,050h,002h,003h,0ffh,0f0h,050h,002h,0fch,003h,0ffh,050h,003h,0ebh	; a0a5  ...P....P....P..
	defb 0eah,0c0h,050h,002h,0f0h,00fh,0ffh,050h,003h,001h,0ffh,050h,004h,00fh,0ffh,050h	; a0b5  ..P....P...P...P
	defb 002h,0fah,0afh,0ffh,050h,004h,00fh,0ffh,050h,002h,053h,009h,050h,002h,053h,003h	; a0c5  ....P...P.S.P.S.
	defb 0c0h,050h,003h,003h,0ffh,050h,004h,07fh,0c0h,050h,003h,003h,0ffh,0fch,050h,002h	; a0d5  .P...P...P....P.
	defb 00fh,0ffh,0f0h,050h,003h,03bh,0fch,050h,002h,003h,053h,002h,0c0h,050h,003h,003h	; a0e5  ...P.;.P..S..P..
	defb 0ffh,0c0h,050h,003h,00fh,053h,002h,0c0h,000h,003h,0ffh,050h,006h,00fh,0ffh,0c0h	; a0f5  ..P..S.....P....
	defb 00fh,0fch,050h,007h,03fh,0c0h,003h,0fch,050h,007h,00fh,0c0h,00fh,0fch,050h,007h	; a105  ..P.?...P.....P.
	defb 03bh,000h,03fh,0fch,050h,007h,03eh,0c0h,03fh,0fch,050h,004h,0ffh,050h,002h,00fh	; a115  ;.?.P.>.?.P..P..
	defb 0f0h,00fh,0fch,050h,004h,0ffh,0fch,050h,002h,0fch,003h,0fch,050h,003h,053h,003h	; a125  ...P...P....P.S.
	defb 0fch,000h,03ch,003h,0ffh,050h,003h,00fh,0ffh,0bfh,0fch,000h,03ch,003h,0ffh,050h	; a135  ..<..P......<..P
	defb 003h,00fh,0afh,0efh,0fch,050h,002h,00fh,0f0h,050h,003h,00fh,0bfh,0feh,0fch,050h	; a145  .....P...P.....P
	defb 002h,00fh,0f0h,050h,003h,0ffh,0efh,0fah,053h,002h,000h,00fh,0f0h,050h,003h,0abh	; a155  ...P....S....P..
	defb 0ebh,0fah,0fch,000h,003h,053h,002h,050h,003h,0ffh,0efh,0ffh,0fch,000h,003h,053h	; a165  .....S.P.......S
	defb 002h,050h,003h,0ffh,0bfh,0ffh,0fch,003h,053h,003h,050h,003h,0ffh,0fch,050h,002h	; a175  .P......S.P...P.
	defb 003h,053h,003h,050h,006h,03fh,053h,004h,050h,006h,03fh,0f0h,000h,003h,0ffh,0fch	; a185  .S.P.?S.P.?.....
	defb 050h,004h,003h,0fbh,0f0h,000h,003h,0bfh,0c0h,050h,004h,003h,0afh,0f0h,000h,003h	; a195  P........P......
	defb 0efh,0c0h,000h,0eeh,0ech,000h,003h,0ffh,0f0h,000h,003h,0bfh,0c0h,000h,0ffh,0fch	; a1a5  ................
	defb 000h,00fh,0ffh,0c0h,000h,00fh,0ffh,0fch,000h,0ffh,0fch,000h,00fh,0ffh,0c0h,000h	; a1b5  ................
	defb 00fh,0fch,000h,003h,0ffh,0fch,000h,00fh,0ffh,0c0h,000h,00fh,0f0h,000h,003h,0ffh	; a1c5  ................
	defb 0fch,000h,00fh,0ffh,0c0h,000h,00fh,0f0h,000h,003h,0ffh,0fch,000h,003h,0ffh,0c0h	; a1d5  ................
	defb 000h,03fh,0f0h,050h,002h,003h,0fch,000h,003h,0ffh,0c0h,000h,03fh,0ffh,0c0h,000h	; a1e5  .?.P........?...
	defb 003h,0fch,000h,003h,0ffh,0c0h,000h,03fh,0bfh,0c0h,000h,03fh,0fch,000h,003h,0ffh	; a1f5  .......?...?....
	defb 0c0h,000h,053h,002h,0c0h,000h,03fh,0bfh,000h,003h,0ffh,0c0h,000h,03fh,0fch,050h	; a205  ..S...?......?.P
	defb 002h,0feh,0f0h,050h,002h,0ffh,000h,003h,0ffh,0fch,050h,002h,0ffh,0fch,050h,002h	; a215  ...P......P...P.
	defb 0ffh,050h,002h,03fh,0fch,050h,002h,0feh,0fch,000h,00fh,0fch,050h,002h,053h,005h	; a225  .P.?.P......P.S.
	defb 0fch,000h,00fh,0fch,050h,002h,0ffh,0c0h,050h,005h,003h,0f0h,000h,003h,0ffh,0fch	; a235  ....P...P.......
	defb 050h,008h,003h,0ffh,0ach,050h,009h,01fh,0bbh,050h,003h,00fh,053h,002h,050h,003h	; a245  P....P...P..S.P.
	defb 01fh,0ffh,050h,003h,00fh,0afh,0ffh,052h,003h,0afh,0ffh,080h,050h,006h,003h,0f0h	; a255  ..P....R....P...
	defb 003h,0fch,050h,007h,003h,0f0h,003h,0fch,050h,003h,0eah,052h,002h,0c0h,003h,0fch	; a265  ..P.....P..R....
	defb 003h,0f0h,050h,003h,00fh,053h,002h,0f0h,000h,0fch,00fh,0ffh,050h,003h,053h,004h	; a275  ..P..S......P.S.
	defb 050h,002h,00fh,0f0h,050h,002h,002h,0ebh,0eah,0feh,0beh,0a0h,000h,00fh,0f0h,050h	; a285  P...P..........P
	defb 003h,03ah,0feh,0ffh,0feh,050h,002h,02fh,0f0h,050h,003h,0bfh,053h,003h,050h,002h	; a295  .:...P./.P..S.P.
	defb 03fh,0fch,050h,003h,053h,002h,0fch,050h,003h,0afh,0fch,050h,003h,007h,0ffh,0fch	; a2a5  ?.P.S..P...P....
	defb 050h,003h,0ffh,0f8h,050h,003h,007h,0ffh,050h,004h,0ffh,0f8h,050h,003h,007h,0ffh	; a2b5  P...P...P...P...
	defb 050h,004h,003h,0f8h,050h,003h,007h,0ffh,000h,00bh,0a0h,000h,003h,0feh,0a8h,050h	; a2c5  P...P..........P
	defb 002h,007h,0fch,000h,00fh,0f0h,000h,003h,0ffh,0c0h,050h,002h,03fh,0fch,00fh,0ffh	; a2d5  ..........P.?...
	defb 0f0h,000h,003h,0ffh,050h,002h,00fh,0ffh,0fch,00fh,0ffh,0c0h,000h,00bh,0ffh,050h	; a2e5  ....P..........P
	defb 002h,00fh,0f0h,050h,002h,00fh,0c0h,000h,02bh,0ffh,0c0h,002h,0aeh,0a0h,000h,00ah	; a2f5  ...P....+.......
	defb 0ffh,0c0h,000h,00bh,0ffh,0c0h,002h,0aah,050h,002h,00fh,0ffh,0c0h,000h,00bh,0f0h	; a305  ........P.......
	defb 000h,003h,0fah,050h,002h,00bh,0ffh,0c0h,000h,00bh,0f0h,000h,003h,0fah,000h,03fh	; a315  ...P...........?
	defb 0ffh,0feh,0c0h,0efh,0ffh,0f0h,050h,004h,03fh,0ffh,0feh,0c0h,0efh,053h,008h,0feh	; a325  ......P.?....S..
	defb 0c0h,0efh,0ffh,0f0h,050h,003h,003h,053h,002h,0feh,0c0h,0efh,0ffh,0f0h,003h,0ffh	; a335  ....P..S........
	defb 000h,003h,053h,002h,0feh,0c0h,0efh,0ffh,055h,000h	; a345  ..S.....U.

; ----------------------------------------------------------------------
; DATOS enemigos_nivel_5: 50, en cuatro listas: fila, columna, tipo y golpes
;   con manera de moverse; FF, valor y cuantos
;   0xa34f..0xa404  (181 bytes)
DATA_enemigos_nivel_5:
	defb 032h,01eh,01dh,020h,023h,01fh,022h,01ch,00ah,028h,01ch,00ah,016h,003h,009h,018h	; a34f  2.. #."..(......
	defb 028h,01bh,026h,029h,01bh,01bh,00ah,01bh,01bh,005h,024h,029h,009h,026h,016h,023h	; a35f  (.&)......$).&.#
	defb 016h,006h,023h,006h,009h,006h,00ah,00bh,00bh,01ch,00bh,021h,027h,009h,029h,00ah	; a36f  ..#........!'.).
	defb 022h,007h,008h,012h,0ffh,028h,003h,03ah,040h,058h,068h,068h,076h,080h,0bch,0cah	; a37f  "....(.:@Xhhv...
	defb 026h,026h,04ah,04ch,04ch,04eh,052h,058h,05ah,05eh,064h,09ch,0fah,0fah,0feh,002h	; a38f  &&JLLNRXZ^d.....
	defb 048h,048h,050h,052h,056h,05ch,064h,068h,068h,094h,0a0h,0a0h,0ach,0aeh,0dah,0e6h	; a39f  HHPRV\dhh.......
	defb 0f4h,02ah,030h,07ah,0b0h,06ch,0ffh,050h,003h,040h,040h,050h,028h,040h,040h,0ffh	; a3af  .*0z.l.P.@@P(@@.
	defb 028h,003h,029h,02dh,03dh,02dh,051h,06dh,02dh,02dh,029h,0ffh,02dh,004h,04dh,02dh	; a3bf  (.)-=-Qm--).-.M-
	defb 02eh,0ffh,02ah,003h,02eh,02ah,02eh,052h,02eh,06eh,0ffh,02ah,005h,04eh,02ah,03eh	; a3cf  ..*..*.R.n.*.N*>
	defb 02bh,0ffh,02fh,003h,00eh,0ffh,008h,003h,01eh,01eh,008h,0ffh,01eh,008h,01fh,01eh	; a3df  +./.............
	defb 008h,00eh,0ffh,01eh,007h,024h,0ffh,01eh,008h,008h,01eh,00eh,0ffh,01eh,005h,024h	; a3ef  .....$.........$
	defb 01eh,01fh,0ffh,01eh,004h	; a3ff

; ----------------------------------------------------------------------
; DATOS columnas_nivel_6: Que trozo va en cada una de las 480 columnas; FF,
;   trozo y cuantas veces
;   0xa404..0xa4ec  (232 bytes)
DATA_columnas_nivel_6:
	defb 0ffh,000h,00eh,001h,0ffh,000h,007h,0ffh,002h,015h,0ffh,003h,005h,004h,004h,005h	; a404  ................
	defb 0ffh,006h,003h,007h,007h,0ffh,008h,010h,0ffh,009h,003h,0ffh,00ah,007h,0ffh,00bh	; a414  ................
	defb 004h,0ffh,00ch,003h,0ffh,00dh,007h,00eh,00eh,0ffh,00fh,003h,0ffh,010h,004h,0ffh	; a424  ................
	defb 011h,006h,0ffh,012h,004h,0ffh,013h,009h,0ffh,014h,003h,015h,0ffh,016h,004h,017h	; a434  ................
	defb 017h,0ffh,018h,004h,0ffh,019h,004h,0ffh,01ah,006h,0ffh,01bh,005h,01ch,01ch,0ffh	; a444  ................
	defb 01dh,00bh,0ffh,01eh,013h,0ffh,01fh,004h,0ffh,020h,006h,021h,021h,0ffh,022h,006h	; a454  ......... .!!.".
	defb 0ffh,023h,003h,0ffh,024h,003h,025h,025h,0ffh,026h,003h,027h,027h,028h,028h,0ffh	; a464  .#..$.%%.&.''((.
	defb 029h,003h,0ffh,028h,007h,0ffh,02ah,005h,02bh,02bh,0ffh,02ch,00bh,0ffh,02dh,019h	; a474  )..(..*.++.,..-.
	defb 0ffh,02eh,003h,02fh,02fh,0ffh,030h,009h,031h,032h,032h,0ffh,033h,003h,0ffh,032h	; a484  ...//.0.122.3..2
	defb 009h,0ffh,034h,00eh,035h,035h,0ffh,036h,008h,037h,037h,038h,039h,03ah,03ah,0ffh	; a494  ..4.55.6.7789::.
	defb 03bh,003h,03ch,03ch,03dh,03eh,03fh,040h,040h,0ffh,041h,003h,0ffh,042h,005h,0ffh	; a4a4  ;.<<=>?@@.A..B..
	defb 043h,005h,0ffh,044h,003h,0ffh,045h,003h,0ffh,046h,006h,0ffh,047h,005h,0ffh,048h	; a4b4  C..D..E..F..G..H
	defb 003h,0ffh,049h,006h,0ffh,04ah,008h,04bh,0ffh,04ah,00bh,04ch,0ffh,04ah,004h,0ffh	; a4c4  ..I..J.K.J.L.J..
	defb 04dh,003h,04eh,04eh,04fh,050h,0ffh,04fh,00ah,051h,0ffh,04fh,00ch,0ffh,052h,010h	; a4d4  M.NNOP.O.Q.O..R.
	defb 0ffh,053h,008h,054h,054h,0ffh,055h,014h	; a4e4  .S.TT.U.

; ----------------------------------------------------------------------
; DATOS trozos_nivel_6: 86 trozos de columna de 11 bytes: 44 letras de dos
;   bits. 5x repite la letra x
;   0xa4ec..0xa80e  (802 bytes)
DATA_trozos_nivel_6:
	defb 053h,002h,0ech,00eh,053h,009h,0eeh,0aeh,053h,009h,0ech,00eh,053h,002h,0fch,050h	; a4ec  S...S...S...S..P
	defb 003h,00fh,0ffh,0f0h,050h,002h,003h,0ffh,0fch,050h,003h,00fh,0ffh,0f0h,050h,002h	; a4fc  ....P....P....P.
	defb 002h,052h,002h,080h,050h,002h,0afh,0ffh,0f0h,050h,002h,002h,052h,002h,080h,02ch	; a50c  .R..P....P..R..,
	defb 000h,0afh,0ffh,0f0h,050h,002h,003h,0ffh,0fch,000h,02ch,000h,00eh,053h,002h,050h	; a51c  ....P.....,..S.P
	defb 002h,053h,002h,0fch,000h,02ch,000h,00fh,0fch,050h,003h,003h,0ffh,0fch,000h,02ch	; a52c  .S...,...P.....,
	defb 000h,00fh,0fch,050h,003h,003h,0ffh,0fch,00ah,0aah,0a8h,00fh,0f0h,050h,003h,03eh	; a53c  ...P.........P.>
	defb 0aah,0ach,00fh,0ffh,0fch,00fh,0f0h,050h,004h,0ffh,0fch,000h,03eh,0bch,00fh,0c0h	; a54c  .......P....>...
	defb 050h,004h,0ffh,0fch,000h,03fh,0fch,00fh,0c0h,050h,003h,003h,0ebh,0c0h,050h,002h	; a55c  P....?...P....P.
	defb 0fch,00fh,0c0h,03ch,050h,002h,003h,0ffh,0c0h,050h,002h,03ch,00fh,0c0h,0fch,050h	; a56c  ...<P....P.<...P
	defb 002h,03fh,0ffh,0c0h,050h,002h,03ch,00fh,0c0h,0eah,0b0h,003h,053h,002h,0fch,050h	; a57c  .?..P.<.....S..P
	defb 002h,0fch,00fh,0c0h,0ffh,0c0h,000h,00fh,0ffh,0fch,000h,00fh,0ech,00fh,0c0h,0ffh	; a58c  ................
	defb 050h,002h,053h,002h,0f0h,000h,003h,0fch,00fh,0c0h,0fch,000h,00fh,0ebh,0ebh,0c0h	; a59c  P.S.............
	defb 050h,002h,0fch,00fh,0c0h,0f0h,000h,053h,003h,0f0h,050h,002h,0ech,00fh,0c0h,0f0h	; a5ac  P......S..P.....
	defb 003h,0c0h,000h,0aah,080h,000h,003h,0fch,00fh,0c0h,0f0h,003h,0c0h,050h,004h,003h	; a5bc  .............P..
	defb 0ech,00fh,0c0h,0f0h,003h,0c0h,00ah,0aah,0a0h,000h,00fh,0ech,00fh,0c0h,0f8h,00bh	; a5cc  ................
	defb 000h,03fh,0ffh,0f0h,000h,00fh,0fch,00fh,0c0h,0fch,00bh,003h,0eah,0bah,0ach,000h	; a5dc  .?..............
	defb 003h,0fch,00fh,0c0h,0f0h,00fh,003h,053h,002h,0fch,000h,003h,0fch,00fh,0c0h,0f0h	; a5ec  .......S........
	defb 000h,003h,053h,002h,0fch,000h,003h,0fch,00fh,0c0h,0f0h,000h,003h,053h,005h,0fch	; a5fc  ..S..........S..
	defb 00fh,0c0h,0ffh,0b0h,03bh,053h,005h,0fch,00fh,0c0h,0f0h,050h,002h,003h,0bfh,0b0h	; a60c  ....;S.....P....
	defb 050h,003h,00fh,0c0h,0f0h,050h,002h,003h,0ffh,0fch,050h,003h,0ffh,0c0h,0f0h,050h	; a61c  P....P....P....P
	defb 002h,003h,053h,002h,050h,002h,003h,0ffh,0c0h,0f0h,03fh,053h,004h,050h,002h,003h	; a62c  ..S.P.....?S.P..
	defb 0ffh,0c0h,0f0h,03fh,053h,003h,0c0h,050h,003h,03fh,0c0h,0f0h,03fh,053h,002h,0fch	; a63c  ...?S..P.?..?S..
	defb 050h,004h,03fh,0c0h,0f0h,03fh,053h,002h,0fch,003h,0bfh,053h,002h,0bfh,0c0h,0f0h	; a64c  P.?..?S....S....
	defb 03ch,000h,003h,0fch,003h,053h,004h,0c0h,0f0h,03ch,000h,003h,0fch,050h,004h,007h	; a65c  <....S...<...P..
	defb 0c0h,0f0h,03ch,050h,002h,03ah,0c0h,050h,003h,007h,0c0h,000h,03ch,050h,002h,03fh	; a66c  ..<P.:.P....<P.?
	defb 0c0h,050h,003h,007h,0c0h,000h,03ch,050h,007h,007h,0ffh,0f0h,03ch,000h,003h,0ffh	; a67c  .P....<P....<...
	defb 0c0h,050h,003h,00fh,0ffh,0f0h,03eh,0aeh,0abh,0ffh,0c0h,050h,003h,00fh,0ffh,0f0h	; a68c  .P....>....P....
	defb 03fh,053h,004h,0fbh,003h,0bfh,053h,002h,0f0h,050h,002h,00eh,0eeh,0ech,050h,003h	; a69c  ?S....S..P....P.
	defb 0ffh,0c0h,050h,003h,053h,002h,0fch,050h,003h,0ffh,0c0h,050h,003h,053h,002h,0fch	; a6ac  ..P.S..P...P.S..
	defb 00eh,0aeh,0bbh,0ffh,0c0h,0fch,000h,003h,053h,002h,0fch,00eh,0aeh,0bbh,0ffh,0c0h	; a6bc  ........S.......
	defb 0fch,000h,003h,053h,002h,0c0h,050h,003h,00fh,0c0h,0f0h,050h,002h,03fh,0ffh,0c0h	; a6cc  ...S..P....P.?..
	defb 050h,003h,00fh,0c0h,0fch,050h,002h,03fh,0ffh,0c0h,050h,003h,00fh,0c0h,0fch,050h	; a6dc  P....P.?..P....P
	defb 002h,053h,002h,0c0h,050h,003h,00fh,0c0h,0feh,052h,002h,053h,002h,0c0h,050h,003h	; a6ec  .S..P....R.S..P.
	defb 00fh,0c0h,053h,005h,0c0h,052h,003h,0afh,0c0h,00fh,053h,004h,0c0h,002h,052h,002h	; a6fc  ..S..R....S...R.
	defb 0afh,0c0h,00fh,0f0h,000h,003h,0ffh,0c0h,003h,053h,002h,0efh,0c0h,00fh,0f0h,000h	; a70c  .........S......
	defb 003h,0ffh,0c0h,050h,003h,02fh,0f0h,000h,0f0h,000h,003h,0ffh,0c0h,050h,003h,02fh	; a71c  ...P./.......P./
	defb 0fch,050h,005h,0f0h,050h,003h,02fh,0fch,050h,005h,0f0h,050h,003h,007h,0fch,050h	; a72c  .P..P./.P..P...P
	defb 005h,053h,002h,050h,002h,007h,0ffh,050h,005h,053h,002h,050h,002h,007h,0ffh,050h	; a73c  .S.P...P.S.P...P
	defb 006h,007h,050h,002h,007h,0ffh,0c0h,050h,005h,007h,050h,002h,007h,0ffh,0fch,050h	; a74c  ..P....P..P....P
	defb 005h,007h,050h,002h,007h,0ffh,0fch,050h,005h,007h,0f0h,000h,03fh,053h,002h,0c0h	; a75c  ..P....P....?S..
	defb 050h,004h,007h,0f0h,000h,03fh,053h,006h,0f0h,007h,0c0h,03bh,0bfh,053h,006h,0fch	; a76c  P....?S....;.S..
	defb 007h,0c0h,03fh,053h,009h,0c0h,03fh,0ffh,0fch,050h,008h,03fh,0ffh,0fch,050h,003h	; a77c  ..?S..?..P.?..P.
	defb 003h,053h,006h,0fch,050h,003h,003h,0ffh,050h,003h,007h,0efh,0fch,050h,003h,003h	; a78c  .S..P...P....P..
	defb 0ffh,003h,0c0h,000h,007h,0fbh,0fch,050h,003h,003h,0ffh,003h,0ffh,0fch,007h,0fbh	; a79c  .......P........
	defb 0fch,050h,003h,003h,0ffh,003h,0c0h,053h,003h,0fch,050h,003h,003h,0fch,003h,0c0h	; a7ac  .P.....S..P.....
	defb 000h,007h,0ffh,0fch,050h,002h,053h,002h,0fch,00fh,0c0h,000h,006h,0ffh,0fch,050h	; a7bc  ....P.S........P
	defb 002h,0f0h,050h,002h,00fh,0c0h,000h,006h,0ffh,0fch,050h,002h,0f0h,050h,002h,00fh	; a7cc  ..P.......P..P..
	defb 0ffh,0fch,007h,0bfh,0fch,050h,002h,0f0h,050h,002h,00fh,0c0h,053h,002h,0fbh,0fch	; a7dc  .....P..P...S...
	defb 050h,002h,0f0h,000h,053h,002h,0feh,0c0h,0efh,0ffh,0fch,050h,004h,053h,002h,0feh	; a7ec  P...S......P.S..
	defb 0c0h,0efh,053h,005h,0f0h,053h,002h,0feh,0c0h,0efh,053h,008h,0feh,0c0h,0efh,0ffh	; a7fc  ..S..S....S.....
	defb 050h,000h	; a80c

; ----------------------------------------------------------------------
; DATOS enemigos_nivel_6: 73, en cuatro listas: fila, columna, tipo y golpes
;   con manera de moverse; FF, valor y cuantos
;   0xa80e..0xa905  (247 bytes)
DATA_enemigos_nivel_6:
	defb 049h,01ch,01fh,022h,028h,028h,01fh,009h,009h,01ch,01eh,007h,010h,01ch,011h,00ah	; a80e  I.."((..........
	defb 011h,020h,011h,00dh,00fh,011h,00dh,00fh,011h,00dh,00fh,011h,018h,00dh,00fh,011h	; a81e  . ..............
	defb 00dh,00fh,011h,00dh,00fh,011h,00dh,00fh,0ffh,011h,003h,020h,020h,00ah,020h,00ah	; a82e  ...........  . .
	defb 020h,00dh,020h,00eh,019h,026h,0ffh,018h,003h,01ch,0ffh,011h,004h,020h,020h,003h	; a83e   . ..&.......  .
	defb 005h,007h,009h,018h,018h,021h,020h,012h,012h,0ffh,02eh,003h,038h,040h,068h,084h	; a84e  .....! .....8@h.
	defb 0b2h,0bch,0e4h,002h,004h,00ch,060h,0ffh,06ch,003h,0a2h,0ffh,0aah,003h,0ffh,0aeh	; a85e  ......`.l.......
	defb 003h,0ffh,0b2h,003h,0b4h,0ffh,0b6h,003h,0ffh,0bah,003h,0ffh,0beh,003h,0ffh,0c2h	; a86e  ................
	defb 003h,0cah,0ceh,0d8h,004h,010h,012h,04ah,054h,062h,064h,066h,078h,0a0h,0a4h,0ach	; a87e  .......JTbdfx...
	defb 0b4h,0cah,0ech,0f2h,0f8h,0feh,00eh,024h,0ffh,02eh,004h,034h,03ah,03ch,054h,090h	; a88e  .......$...4:<T.
	defb 094h,0ffh,050h,003h,0ffh,014h,003h,0ffh,02ch,004h,0ffh,02dh,003h,015h,029h,015h	; a89e  ..P.....,..-..).
	defb 02dh,04dh,0ffh,005h,009h,02dh,0ffh,005h,00ch,04dh,06dh,02dh,02ah,02eh,02ah,02eh	; a8ae  -M...-...Mm-*.*.
	defb 02ah,052h,02ah,06eh,016h,0ffh,02eh,004h,052h,0ffh,04eh,004h,02bh,02bh,0ffh,003h	; a8be  *R*n....R.N.++..
	defb 004h,017h,017h,02bh,02bh,053h,06fh,0ffh,008h,003h,0ffh,06dh,003h,0ffh,01eh,007h	; a8ce  ...++So....m....
	defb 06dh,01eh,06dh,01eh,004h,0ffh,07eh,009h,01eh,0ffh,07eh,00ch,004h,00eh,0ffh,01eh	; a8de  m.m...~...~.....
	defb 006h,008h,01eh,00eh,06dh,0ffh,01eh,004h,008h,0ffh,004h,004h,01eh,01eh,0ffh,04dh	; a8ee  ....m..........M
	defb 004h,06dh,06dh,01eh,01eh,008h,00eh	; a8fe

; ----------------------------------------------------------------------
; DATOS columnas_nivel_7: Que trozo va en cada una de las 480 columnas; FF,
;   trozo y cuantas veces
;   0xa905..0xa9f0  (235 bytes)
DATA_columnas_nivel_7:
	defb 0ffh,000h,00eh,001h,0ffh,000h,008h,0ffh,002h,004h,003h,004h,005h,006h,007h,0ffh	; a905  ................
	defb 008h,004h,009h,009h,0ffh,004h,004h,0ffh,009h,003h,00ah,00ah,00bh,00ah,00ah,0ffh	; a915  ................
	defb 00ch,004h,0ffh,00ah,005h,00dh,00ah,00ah,0ffh,00ch,004h,0ffh,00ah,005h,00bh,00bh	; a925  ................
	defb 0ffh,00eh,004h,0ffh,00fh,008h,0ffh,010h,004h,011h,0ffh,012h,003h,0ffh,013h,004h	; a935  ................
	defb 0ffh,014h,003h,0ffh,012h,008h,015h,015h,016h,016h,017h,0ffh,012h,007h,0ffh,018h	; a945  ................
	defb 006h,0ffh,019h,003h,01ah,01bh,01ch,0ffh,01dh,005h,01eh,0ffh,01fh,003h,0ffh,020h	; a955  ............... 
	defb 003h,0ffh,018h,00bh,021h,0ffh,022h,009h,0ffh,023h,00eh,0ffh,024h,003h,0ffh,025h	; a965  ....!."..#..$..%
	defb 008h,0ffh,026h,00eh,0ffh,027h,003h,026h,026h,0ffh,028h,009h,0ffh,029h,003h,0ffh	; a975  ..&..'.&&.(..)..
	defb 028h,00ah,0ffh,02ah,003h,0ffh,02bh,00bh,02ah,02ah,02ch,0ffh,02dh,00bh,0ffh,02eh	; a985  (..*..+.**,.-...
	defb 005h,0ffh,02fh,016h,0ffh,030h,006h,0ffh,031h,012h,0ffh,032h,005h,0ffh,033h,00ch	; a995  ../..0..1..2..3.
	defb 0ffh,031h,006h,0ffh,034h,003h,0ffh,035h,004h,0ffh,036h,004h,037h,0ffh,038h,006h	; a9a5  .1..4..5..6.7.8.
	defb 0ffh,039h,004h,0ffh,03ah,00ah,0ffh,03bh,003h,0ffh,03ch,00dh,0ffh,03dh,003h,0ffh	; a9b5  .9..:..;..<..=..
	defb 03eh,007h,03fh,03fh,0ffh,040h,003h,0ffh,041h,005h,0ffh,042h,006h,0ffh,043h,012h	; a9c5  >.??.@..A..B..C.
	defb 0ffh,044h,003h,0ffh,045h,003h,046h,047h,047h,048h,0ffh,049h,006h,0ffh,04ah,004h	; a9d5  .D..E.FGGH.I..J.
	defb 0ffh,04bh,00bh,0ffh,04ch,003h,04dh,04dh,0ffh,04eh,013h	; a9e5  .K..L.MM.N.

; ----------------------------------------------------------------------
; DATOS trozos_nivel_7: 79 trozos de columna de 11 bytes: 44 letras de dos
;   bits. 5x repite la letra x
;   0xa9f0..0xace0  (752 bytes)
DATA_trozos_nivel_7:
	defb 053h,002h,0ech,00eh,053h,009h,0eeh,0aeh,053h,009h,0ech,00eh,053h,002h,0c0h,050h	; a9f0  S...S...S...S..P
	defb 003h,00fh,053h,002h,0ech,00eh,053h,002h,0c0h,03fh,0ffh,0f0h,00fh,053h,002h,0ech	; aa00  ..S...S..?...S..
	defb 00eh,053h,002h,0c0h,000h,00fh,0f0h,00fh,053h,002h,0ech,00eh,053h,002h,0c0h,050h	; aa10  .S......S...S..P
	defb 002h,0f0h,00fh,053h,002h,0ech,00eh,053h,002h,0c0h,050h,002h,030h,00fh,053h,002h	; aa20  ...S...S..P.0.S.
	defb 0ech,00eh,053h,003h,0f0h,00ch,030h,00fh,053h,002h,0ech,00eh,053h,003h,0f0h,00fh	; aa30  ..S...0.S...S...
	defb 0f0h,00fh,053h,002h,0ech,00eh,053h,002h,0c0h,030h,00eh,0f0h,00fh,0c0h,050h,003h	; aa40  ..S...S..0....P.
	defb 003h,0feh,0c0h,030h,00eh,0f0h,00fh,0c0h,050h,003h,003h,0feh,0c0h,03fh,0feh,0f0h	; aa50  ...0....P....?..
	defb 00fh,0c0h,050h,003h,003h,0efh,0c0h,000h,00eh,0f0h,00fh,0c0h,050h,003h,003h,0efh	; aa60  ..P.........P...
	defb 0ffh,0f0h,00fh,0b0h,00fh,0c0h,050h,006h,03fh,0ffh,0b0h,00fh,0fah,0aah,0aeh,0aah	; aa70  ......P.?.......
	defb 0bah,0abh,0aah,0eah,0ebh,0b0h,00fh,0c0h,050h,009h,001h,0c0h,050h,003h,003h,0ffh	; aa80  ........P...P...
	defb 0c0h,050h,003h,001h,0c0h,050h,003h,001h,0aah,0c0h,050h,003h,001h,0c0h,050h,002h	; aa90  .P...P....P...P.
	defb 028h,001h,0ebh,0c0h,050h,003h,001h,0c0h,050h,003h,001h,0aah,0c0h,050h,002h,028h	; aaa0  (...P...P....P.(
	defb 001h,0c0h,000h,0f0h,000h,001h,0ebh,0c0h,050h,003h,001h,0c0h,000h,0f0h,000h,001h	; aab0  ........P.......
	defb 0aah,0c0h,003h,0c0h,000h,001h,0c0h,050h,003h,001h,0ffh,0c0h,003h,0c0h,000h,001h	; aac0  .......P........
	defb 0f0h,050h,003h,001h,0ffh,0c0h,050h,003h,001h,0f0h,050h,002h,028h,001h,0aah,0c0h	; aad0  .P....P...P.(...
	defb 050h,003h,001h,0f0h,050h,002h,028h,001h,0aah,0c0h,050h,002h,03ch,001h,0f0h,050h	; aae0  P...P.(...P.<..P
	defb 003h,001h,0ffh,0c0h,050h,002h,03ch,001h,0f0h,050h,003h,003h,0ffh,0c0h,050h,002h	; aaf0  ....P.<..P....P.
	defb 03ch,001h,0f0h,050h,009h,001h,0f0h,000h,0f0h,000h,003h,0ffh,0c0h,050h,003h,001h	; ab00  <..P.........P..
	defb 0f0h,000h,0f0h,000h,001h,0aah,0c0h,050h,003h,001h,0f0h,050h,003h,001h,0ffh,0c0h	; ab10  .......P...P....
	defb 002h,080h,000h,001h,0f0h,03bh,0bbh,0bch,003h,0aah,0c0h,050h,003h,001h,0f0h,03fh	; ab20  .....;.....P...?
	defb 0ffh,0fch,003h,0ffh,0c0h,03bh,0aeh,0aeh,0abh,0f0h,03eh,0eeh,0ech,003h,0ebh,0c0h	; ab30  .....;....>.....
	defb 050h,003h,00fh,0f0h,050h,002h,0fch,003h,0ffh,0c0h,050h,003h,00fh,0f0h,050h,002h	; ab40  P...P.....P...P.
	defb 0ech,003h,0aah,0c0h,0eeh,0abh,0b0h,00fh,0f0h,050h,002h,0b8h,050h,003h,0fbh,0feh	; ab50  .........P..P...
	defb 0f0h,00fh,0f0h,050h,002h,0ech,000h,03ch,000h,053h,002h,0f0h,00fh,0f0h,050h,002h	; ab60  ...P...<.S....P.
	defb 0fch,050h,003h,0ebh,050h,002h,00fh,0f0h,050h,002h,0fch,000h,028h,000h,0beh,050h	; ab70  .P..P...P...(..P
	defb 002h,00fh,0fbh,000h,0efh,0fch,000h,03ch,000h,0beh,050h,002h,00fh,0fbh,000h,0efh	; ab80  .......<..P.....
	defb 0fch,050h,003h,0ebh,050h,002h,00fh,0fbh,000h,0efh,0fch,000h,028h,050h,004h,00fh	; ab90  .P..P.......(P..
	defb 0fbh,000h,0efh,0fch,050h,006h,00fh,0fbh,000h,0efh,053h,003h,0c0h,03fh,050h,002h	; aba0  ....P.....S..?P.
	defb 00fh,0f0h,050h,004h,0eah,0c0h,02eh,050h,002h,00fh,0f0h,050h,002h,053h,003h,0c0h	; abb0  ..P....P...P.S..
	defb 03fh,050h,002h,00fh,0f0h,050h,002h,0ech,050h,003h,03bh,050h,002h,00fh,0f0h,050h	; abc0  ?P...P..P.;P...P
	defb 002h,0fch,050h,006h,00fh,0f0h,050h,002h,0fch,003h,0bbh,0efh,0bbh,050h,002h,00fh	; abd0  ..P...P......P..
	defb 0f0h,050h,002h,0fch,050h,003h,03ah,0aah,0b0h,00fh,0f0h,050h,002h,0fch,050h,002h	; abe0  .P..P.:....P..P.
	defb 00ch,02fh,0ffh,0e0h,00fh,0f0h,02ah,0aah,0a8h,050h,002h,00ch,03fh,0ffh,0f0h,00fh	; abf0  ./....*..P..?...
	defb 0f0h,03fh,0ffh,0fch,050h,002h,00fh,053h,002h,0f0h,00fh,0f0h,03fh,0ffh,0fch,050h	; ac00  .?..P..S....?..P
	defb 003h,03ah,0aah,0b0h,00fh,0f0h,03fh,0ffh,0fch,050h,006h,00fh,0f0h,03fh,0ffh,0feh	; ac10  .:....?..P...?..
	defb 052h,006h,0afh,0f0h,03ch,050h,002h,003h,0ffh,0c0h,000h,003h,0fch,00fh,0f0h,03ch	; ac20  R...<P.........<
	defb 00eh,0abh,003h,0aah,0c0h,0ebh,003h,0ach,00fh,0f0h,050h,009h,00fh,0ffh,0fch,00eh	; ac30  ..........P.....
	defb 0abh,003h,0aah,0c0h,0ebh,003h,0ach,00fh,0ffh,0fch,000h,03fh,003h,0ffh,0c0h,0ffh	; ac40  ...........?....
	defb 003h,0fch,00fh,0ffh,0fch,000h,03fh,050h,003h,0ffh,050h,002h,00fh,052h,002h,0a0h	; ac50  ......?P..P..R..
	defb 03fh,053h,009h,0f0h,03fh,053h,002h,0c0h,050h,003h,007h,0c0h,050h,003h,00ah,0aah	; ac60  ?S..?S..P...P...
	defb 080h,050h,003h,007h,0c0h,050h,003h,00bh,0ffh,0c0h,053h,002h,0c0h,037h,0c0h,03ah	; ac70  .P...P....S..7.:
	defb 0c0h,053h,003h,0c0h,053h,002h,0c0h,037h,0c0h,03fh,0c0h,053h,003h,0c0h,0fch,050h	; ac80  .S..S..7.?.S...P
	defb 002h,007h,0c0h,03fh,0c0h,0fch,050h,003h,0c0h,050h,002h,007h,0c0h,03fh,0c0h,0fch	; ac90  ...?..P..P...?..
	defb 050h,003h,0fch,050h,002h,007h,0c0h,03fh,0c0h,000h,00fh,053h,002h,0feh,0c0h,0efh	; aca0  P..P...?...S....
	defb 0ffh,0c0h,00fh,0c0h,000h,00fh,053h,002h,0feh,0c0h,0efh,0ffh,0fch,00fh,0c0h,000h	; acb0  ......S.........
	defb 00fh,053h,002h,0feh,0c0h,0efh,0ffh,0fch,050h,003h,00fh,053h,002h,0feh,0c0h,0efh	; acc0  .S......P..S....
	defb 053h,005h,00fh,053h,002h,0feh,0c0h,0efh,053h,008h,0feh,0c0h,0efh,0ffh,050h,000h	; acd0  S..S....S.....P.

; ----------------------------------------------------------------------
; DATOS enemigos_nivel_7: 118, en cuatro listas: fila, columna, tipo y golpes
;   con manera de moverse; FF, valor y cuantos
;   0xace0..0xae9c  (444 bytes)
DATA_enemigos_nivel_7:
	defb 076h,023h,022h,01eh,020h,019h,01bh,008h,00ch,00ah,008h,00ch,01eh,020h,019h,01bh	; ace0  v#". ........ ..
	defb 028h,013h,013h,00dh,008h,005h,01bh,01fh,019h,01bh,021h,003h,0ffh,00ah,003h,026h	; acf0  (.........!....&
	defb 028h,006h,006h,023h,024h,004h,006h,023h,00ah,019h,01bh,002h,004h,006h,008h,00ah	; ad00  (..#$..#........
	defb 002h,004h,006h,008h,00ah,002h,004h,006h,008h,00ah,003h,006h,009h,00ah,002h,004h	; ad10  ................
	defb 006h,008h,00ah,002h,004h,006h,008h,00ah,002h,004h,006h,008h,00ah,0ffh,01bh,004h	; ad20  ................
	defb 028h,028h,011h,0ffh,028h,003h,01ah,008h,006h,020h,022h,024h,026h,028h,020h,022h	; ad30  ((..(.... "$&( "
	defb 024h,026h,028h,020h,022h,024h,026h,028h,020h,022h,024h,026h,028h,020h,022h,024h	; ad40  $&( "$&( "$&( "$
	defb 026h,028h,01dh,003h,010h,010h,03ch,03ah,05ah,05ah,072h,072h,07ah,07ah,07eh,082h	; ad50  &(....<:ZZrrzz~.
	defb 082h,08ah,08ah,0ffh,08eh,003h,092h,096h,0c2h,0e0h,014h,018h,01eh,046h,046h,05ah	; ad60  .............FFZ
	defb 05ch,068h,06eh,074h,09ch,09ch,0a4h,0b0h,0beh,0f8h,00ch,00ch,016h,020h,044h,044h	; ad70  \hnt......... DD
	defb 0ffh,048h,005h,0ffh,04ch,005h,0ffh,050h,005h,0ffh,05ch,003h,060h,0ffh,068h,005h	; ad80  .H..L..P..\.`.h.
	defb 0ffh,06ch,005h,0ffh,070h,005h,0a0h,0a4h,0a8h,0ach,0dah,0deh,0e0h,0e2h,0e6h,0f2h	; ad90  .l..p...........
	defb 002h,00ah,046h,0ffh,03eh,005h,0ffh,042h,005h,0ffh,046h,005h,0ffh,04ah,005h,0ffh	; ada0  ..F.>..B..F..J..
	defb 04eh,005h,060h,08ah,092h,096h,06ch,0a8h,0ffh,07ch,004h,000h,000h,098h,090h,090h	; adb0  N.`...l..|......
	defb 07ch,07ch,0a0h,0a0h,014h,09ch,09ch,06ch,06ch,091h,091h,06dh,0a1h,0a1h,091h,015h	; adc0  ||.....ll..m....
	defb 0ffh,04dh,003h,07dh,07dh,0ffh,091h,004h,07eh,07eh,092h,092h,07eh,07eh,0a6h,0ffh	; add0  .M.}}...~~..~~..
	defb 092h,003h,0a6h,0a6h,092h,09ah,092h,0a6h,0a6h,0ffh,092h,003h,0a6h,0ffh,052h,003h	; ade0  ..............R.
	defb 06eh,0a6h,0ffh,092h,003h,0a6h,0a6h,092h,09ah,092h,0a6h,0a6h,0ffh,092h,003h,0a6h	; adf0  n...............
	defb 0ffh,06eh,004h,04eh,04eh,07eh,04eh,04eh,07eh,07fh,07fh,093h,0afh,093h,0b3h,093h	; ae00  .n.NN~NN~.......
	defb 0afh,0b7h,0b3h,093h,0b3h,0b7h,09fh,0ffh,09bh,003h,09fh,0b7h,0b3h,093h,0b3h,0b7h	; ae10  ................
	defb 0afh,093h,0b3h,093h,0afh,06fh,07fh,053h,06fh,00eh,000h,0ffh,03fh,004h,04dh,04dh	; ae20  .....o.So...?.MM
	defb 01fh,01eh,01eh,03fh,03fh,00dh,00dh,06dh,00dh,00dh,00eh,00eh,01eh,01eh,00eh,00dh	; ae30  ...??..m........
	defb 00dh,01eh,06dh,0ffh,004h,003h,03fh,03fh,0ffh,01eh,004h,03fh,03fh,01eh,01eh,03fh	; ae40  ..m...??...??..?
	defb 03fh,02eh,0ffh,01eh,003h,02eh,02eh,01eh,01fh,01eh,02eh,02eh,0ffh,01eh,003h,02eh	; ae50  ?...............
	defb 0ffh,008h,003h,00eh,02eh,0ffh,01eh,003h,02eh,02eh,01eh,01fh,01eh,02eh,02eh,0ffh	; ae60  ................
	defb 01eh,003h,02eh,0ffh,00eh,004h,004h,004h,03fh,004h,004h,0ffh,03fh,003h,01eh,02bh	; ae70  ........?...?..+
	defb 01dh,02bh,01dh,0ffh,02bh,003h,01dh,0ffh,02bh,003h,0ffh,01fh,003h,0ffh,02bh,003h	; ae80  .+..+...+.....+.
	defb 01dh,0ffh,02bh,003h,01dh,02bh,01dh,02bh,00eh,03fh,008h,00eh	; ae90  ..+..+.+.?..

; ----------------------------------------------------------------------
; DATOS columnas_nivel_8: Que trozo va en cada una de las 480 columnas; FF,
;   trozo y cuantas veces
;   0xae9c..0xaf84  (232 bytes)
DATA_columnas_nivel_8:
	defb 0ffh,000h,00eh,001h,0ffh,000h,007h,0ffh,002h,00dh,0ffh,003h,007h,0ffh,004h,004h	; ae9c  ................
	defb 0ffh,005h,005h,0ffh,006h,005h,0ffh,007h,005h,0ffh,008h,003h,0ffh,009h,005h,0ffh	; aeac  ................
	defb 00ah,015h,0ffh,00bh,005h,0ffh,00ch,009h,0ffh,00dh,005h,0ffh,00eh,008h,0ffh,00fh	; aebc  ................
	defb 003h,010h,0ffh,011h,00ah,012h,012h,011h,011h,013h,013h,014h,014h,015h,015h,014h	; aecc  ................
	defb 014h,013h,013h,011h,011h,012h,012h,0ffh,011h,00ah,016h,0ffh,017h,006h,0ffh,018h	; aedc  ................
	defb 004h,019h,01ah,01ah,01bh,0ffh,01ch,003h,01dh,0ffh,01eh,00bh,0ffh,01fh,004h,020h	; aeec  ............... 
	defb 0ffh,021h,004h,0ffh,01eh,00bh,0ffh,022h,004h,023h,0ffh,024h,004h,0ffh,01eh,007h	; aefc  .!.....".#.$....
	defb 0ffh,020h,005h,0ffh,01eh,00fh,0ffh,023h,005h,0ffh,01eh,00fh,0ffh,021h,005h,0ffh	; af0c  . .....#.....!..
	defb 01eh,00fh,0ffh,022h,005h,025h,025h,026h,0ffh,027h,004h,028h,029h,029h,02ah,0ffh	; af1c  ...".%%&.'.())*.
	defb 01eh,004h,0ffh,021h,005h,0ffh,01eh,003h,0ffh,022h,005h,0ffh,01eh,00ah,021h,0ffh	; af2c  ...!....."....!.
	defb 020h,004h,01fh,0ffh,01eh,018h,02bh,02bh,02ch,0ffh,02dh,004h,02eh,02fh,0ffh,030h	; af3c   .....++,.-../.0
	defb 00bh,031h,031h,032h,032h,033h,034h,035h,035h,034h,033h,032h,032h,031h,031h,0ffh	; af4c  .11223455432211.
	defb 030h,008h,036h,036h,0ffh,037h,00ah,038h,0ffh,039h,005h,0ffh,03ah,003h,0ffh,03bh	; af5c  0.66.7.8.9..:..;
	defb 004h,03ch,0ffh,03dh,003h,0ffh,03eh,004h,03fh,0ffh,040h,004h,0ffh,041h,007h,0ffh	; af6c  .<.=..>.?.@..A..
	defb 042h,004h,0ffh,043h,005h,0ffh,044h,01ah	; af7c  B..C..D.

; ----------------------------------------------------------------------
; DATOS trozos_nivel_8: 69 trozos de columna de 11 bytes: 44 letras de dos
;   bits. 5x repite la letra x
;   0xaf84..0xb20a  (646 bytes)
DATA_trozos_nivel_8:
	defb 053h,002h,0ech,00eh,053h,009h,0eeh,0aeh,053h,009h,0ech,00eh,0ffh,0f0h,050h,004h	; af84  S...S...S.....P.
	defb 003h,053h,002h,0ech,00eh,0ffh,0fah,0aah,0c0h,003h,0ach,003h,053h,002h,0fch,050h	; af94  .S..........S..P
	defb 005h,003h,0fch,003h,0f0h,003h,0fch,050h,005h,003h,0fch,003h,0f0h,003h,0feh,052h	; afa4  .......P.......R
	defb 005h,0abh,0fch,003h,0f0h,050h,007h,003h,0ach,003h,0fbh,0bbh,0bbh,0bbh,0bbh,0bbh	; afb4  .....P..........
	defb 0bbh,0b0h,003h,0ach,003h,0f0h,050h,004h,003h,0aah,0b0h,003h,0fch,003h,0f0h,003h	; afc4  ......P.........
	defb 0abh,0bah,0b0h,003h,0eah,0f0h,003h,0fch,003h,0f0h,003h,0b0h,050h,002h,003h,0aah	; afd4  ............P...
	defb 0b0h,003h,0fch,003h,0f0h,003h,0f0h,002h,0e0h,003h,0eah,0f0h,003h,0fch,003h,0f0h	; afe4  ................
	defb 003h,0b0h,002h,0e0h,050h,003h,003h,0fch,003h,0f0h,003h,0fch,003h,053h,005h,0fch	; aff4  ....P........S..
	defb 003h,0b0h,003h,0c0h,050h,002h,03fh,053h,003h,0fch,003h,0f0h,003h,0c0h,050h,002h	; b004  ....P.?S......P.
	defb 00fh,053h,003h,0fch,003h,0f0h,003h,0c0h,050h,002h,00ch,050h,004h,003h,0f0h,003h	; b014  .S......P..P....
	defb 0c0h,052h,002h,0ach,050h,004h,003h,0f0h,003h,0c0h,050h,002h,00ch,050h,002h,028h	; b024  .R..P.....P..P.(
	defb 000h,003h,0f0h,003h,0c0h,050h,002h,00ch,000h,0ech,050h,002h,003h,0f0h,003h,0c0h	; b034  .....P....P.....
	defb 050h,003h,00ah,0ech,03ch,028h,03fh,0f0h,003h,0c0h,050h,002h,00fh,053h,003h,0f0h	; b044  P...<(?...P..S..
	defb 003h,0f0h,003h,0c0h,050h,003h,00eh,052h,002h,0b0h,003h,0f0h,003h,0c0h,003h,0ffh	; b054  ....P..R........
	defb 0fah,0afh,053h,002h,0f0h,003h,0f0h,003h,0eah,003h,0ffh,0fah,0afh,053h,002h,0f0h	; b064  ..S..........S..
	defb 003h,0c0h,003h,0ffh,003h,053h,005h,0f0h,003h,0c0h,03fh,0ffh,003h,053h,005h,0f0h	; b074  .....S....?..S..
	defb 003h,0c0h,030h,000h,003h,0ffh,0f0h,000h,0a0h,000h,0a0h,00fh,0c0h,030h,000h,053h	; b084  ..0..........0.S
	defb 002h,0f0h,000h,0f0h,000h,0f0h,00fh,0c0h,030h,000h,0a0h,000h,0a0h,000h,0f0h,000h	; b094  ........0.......
	defb 0f0h,00fh,0c0h,030h,000h,0f0h,000h,0f0h,000h,0f0h,050h,002h,00fh,0c0h,030h,000h	; b0a4  ...0......P...0.
	defb 0f0h,050h,003h,0f0h,050h,002h,00fh,0c0h,030h,000h,0f0h,050h,003h,0f0h,000h,0f0h	; b0b4  .P..P...0..P....
	defb 00fh,0c0h,030h,000h,0f0h,000h,0f0h,050h,003h,0f0h,00fh,080h,030h,050h,003h,0f0h	; b0c4  ..0....P....0P..
	defb 050h,003h,0f0h,00fh,0c0h,030h,050h,003h,0f0h,000h,0a0h,000h,0f0h,00fh,0c0h,03fh	; b0d4  P....0P........?
	defb 053h,005h,0f0h,000h,0f0h,00fh,0c0h,050h,002h,0a0h,000h,0a0h,000h,0f0h,000h,0f0h	; b0e4  S......P........
	defb 00fh,0c0h,050h,004h,0f0h,000h,0f0h,000h,0f0h,00fh,0c0h,050h,004h,0f0h,000h,0feh	; b0f4  ..P........P....
	defb 0abh,0fah,0afh,0eah,0b0h,000h,0a0h,000h,0f0h,000h,053h,004h,0c0h,030h,000h,0f0h	; b104  ..........S..0..
	defb 000h,0f0h,000h,053h,004h,0c0h,030h,000h,0f0h,000h,0f0h,000h,0fah,0aah,0f0h,00fh	; b114  ...S..0.........
	defb 0c0h,030h,003h,0f0h,003h,0f0h,003h,0feh,0abh,0f0h,003h,080h,030h,050h,002h,003h	; b124  .0..........0P..
	defb 0f0h,003h,053h,002h,0f0h,003h,0c0h,030h,003h,053h,004h,0f0h,050h,002h,003h,0c0h	; b134  ..S....0.S..P...
	defb 030h,050h,003h,00fh,0ffh,0f0h,050h,002h,003h,0c0h,030h,050h,003h,00ah,050h,004h	; b144  0P....P...0P..P.
	defb 003h,0c0h,030h,050h,003h,00fh,050h,004h,0c3h,0c0h,030h,050h,003h,00fh,050h,003h	; b154  ..0P..P...0P..P.
	defb 0a0h,003h,0c0h,030h,050h,003h,00fh,050h,002h,0f0h,000h,0c3h,0c0h,030h,050h,006h	; b164  ...0P..P.....0P.
	defb 0f0h,000h,0c3h,0c0h,030h,050h,005h,0a0h,000h,0a0h,003h,0c0h,030h,050h,003h,00ch	; b174  ....0P......0P..
	defb 050h,004h,003h,0c0h,03ah,0aeh,0aeh,0bbh,0afh,0c0h,052h,002h,0a0h,003h,0c0h,03fh	; b184  P...:.....R....?
	defb 053h,007h,0f0h,003h,0c0h,050h,009h,003h,0c0h,03fh,0fah,0bfh,053h,002h,0eah,052h	; b194  S....P...?..S..R
	defb 003h,0abh,0c0h,03fh,053h,004h,0c0h,050h,003h,00fh,0c0h,03fh,0c0h,00fh,0eah,0aah	; b1a4  ...?S..P...?....
	defb 0c0h,050h,003h,00fh,0c0h,03fh,0c0h,00fh,053h,002h,0c0h,00fh,0ffh,0c0h,00fh,0c0h	; b1b4  .P...?..S.......
	defb 03ah,0c0h,00bh,080h,050h,002h,00eh,0aah,0c0h,00fh,0c0h,03fh,0c0h,00fh,0c0h,050h	; b1c4  :...P......?...P
	defb 002h,00fh,0c0h,000h,00fh,0c0h,02fh,080h,00eh,0c0h,00fh,053h,002h,0c0h,000h,00fh	; b1d4  ....../....S....
	defb 0c0h,03fh,0c0h,00fh,0c0h,00fh,0ffh,0feh,0c0h,0efh,0ffh,0c0h,003h,0c0h,00fh,0c0h	; b1e4  .?..............
	defb 00fh,0ffh,0feh,0c0h,0efh,0ffh,0c0h,050h,004h,00fh,0ffh,0feh,0c0h,0efh,053h,008h	; b1f4  .......P......S.
	defb 0feh,0c0h,0efh,0ffh,050h,000h	; b204

; ----------------------------------------------------------------------
; DATOS enemigos_nivel_8: 89, en cuatro listas: fila, columna, tipo y golpes
;   con manera de moverse; FF, valor y cuantos
;   0xb20a..0xb328  (286 bytes)
DATA_enemigos_nivel_8:
	defb 059h,0ffh,029h,003h,01fh,003h,01fh,003h,003h,0ffh,00dh,003h,029h,012h,00ch,010h	; b20a  Y.).........)...
	defb 012h,014h,010h,012h,014h,010h,012h,014h,010h,012h,014h,016h,018h,010h,012h,014h	; b21a  ................
	defb 010h,012h,014h,00ch,010h,012h,014h,00eh,010h,012h,006h,008h,00ah,01eh,020h,022h	; b22a  .............. "
	defb 0ffh,003h,003h,006h,008h,00ah,00eh,010h,012h,016h,018h,01ah,01eh,020h,022h,00ch	; b23a  ............. ".
	defb 012h,014h,012h,014h,012h,014h,00ch,012h,014h,016h,018h,01ah,00ch,012h,014h,016h	; b24a  ................
	defb 012h,014h,012h,014h,00ch,012h,014h,026h,00ah,01ah,032h,038h,03eh,050h,05eh,060h	; b25a  .......&..28>P^`
	defb 064h,06ah,0beh,0c2h,0c6h,0cah,0f4h,0ffh,00ah,004h,0ffh,00eh,003h,0ffh,012h,003h	; b26a  dj..............
	defb 0ffh,016h,005h,0ffh,01ah,003h,0ffh,01eh,003h,0ffh,022h,004h,0ffh,07eh,003h,0ffh	; b27a  .........."..~..
	defb 084h,003h,0ffh,08ch,003h,0b2h,0bah,0c2h,0ffh,028h,006h,0ffh,05ah,003h,0ffh,0a8h	; b28a  .........(..Z...
	defb 003h,0ffh,0f2h,003h,0f6h,0f6h,0fah,0fah,0ffh,0feh,004h,000h,000h,0ffh,002h,004h	; b29a  ................
	defb 006h,006h,00ah,00ah,0ffh,00eh,003h,050h,054h,05ch,0ffh,014h,003h,044h,074h,044h	; b2aa  .......PT\...DtD
	defb 074h,074h,0ffh,048h,003h,044h,01ch,065h,0ffh,005h,00ch,079h,079h,0ffh,005h,006h	; b2ba  tt.H.D.e...yy...
	defb 065h,0ffh,005h,003h,0ffh,07dh,009h,0ffh,01dh,003h,0ffh,07eh,00ch,066h,0ffh,006h	; b2ca  e....}.....~.f..
	defb 006h,07eh,006h,006h,07ah,07bh,07bh,07fh,007h,007h,07bh,0ffh,007h,004h,067h,007h	; b2da  .~..z{{...{...g.
	defb 007h,017h,047h,01fh,0ffh,06dh,003h,01ah,008h,01ah,008h,008h,0ffh,05dh,003h,01ah	; b2ea  ..G..m.......]..
	defb 01ah,07bh,0ffh,07dh,00ch,02ah,02ah,0ffh,07dh,006h,07bh,0ffh,07dh,003h,0ffh,03fh	; b2fa  .{.}.**.}.{.}..?
	defb 009h,0ffh,01ah,003h,0ffh,03fh,00ch,07bh,0ffh,07dh,006h,03fh,07dh,07dh,0ffh,02ah	; b30a  .....?.{.}.?}}.*
	defb 003h,03fh,07dh,07dh,02ah,0ffh,07dh,004h,07bh,07dh,07dh,06dh,01ah,01ah	; b31a  .?}}*.}.{}}m..

; ----------------------------------------------------------------------
; DATOS columnas_nivel_9: Que trozo va en cada una de las 480 columnas; FF,
;   trozo y cuantas veces
;   0xb328..0xb45c  (308 bytes)
DATA_columnas_nivel_9:
	defb 0ffh,000h,00eh,001h,0ffh,000h,007h,0ffh,002h,006h,0ffh,003h,003h,004h,004h,0ffh	; b328  ................
	defb 005h,009h,0ffh,006h,003h,0ffh,007h,003h,0ffh,008h,005h,009h,0ffh,00ah,003h,0ffh	; b338  ................
	defb 00bh,003h,0ffh,00ch,003h,00dh,0ffh,00eh,004h,0ffh,00fh,004h,0ffh,010h,003h,0ffh	; b348  ................
	defb 011h,006h,0ffh,012h,004h,013h,014h,015h,0ffh,016h,003h,0ffh,017h,003h,018h,0ffh	; b358  ................
	defb 019h,003h,0ffh,01ah,003h,0ffh,01bh,003h,01ch,01ch,01dh,01dh,01eh,01fh,01fh,0ffh	; b368  ................
	defb 020h,011h,0ffh,021h,003h,0ffh,022h,003h,0ffh,023h,003h,0ffh,024h,003h,0ffh,025h	; b378   ..!.."..#..$..%
	defb 003h,0ffh,026h,005h,027h,027h,028h,029h,0ffh,02ah,003h,029h,0ffh,02bh,003h,0ffh	; b388  ..&.''().*.).+..
	defb 02ch,004h,0ffh,02dh,003h,0ffh,02eh,003h,0ffh,02fh,005h,0ffh,030h,005h,0ffh,031h	; b398  ,..-...../..0..1
	defb 003h,032h,033h,033h,034h,0ffh,035h,004h,036h,036h,037h,038h,038h,0ffh,039h,004h	; b3a8  .2334.5.66788.9.
	defb 0ffh,03ah,005h,0ffh,03bh,003h,0ffh,03ch,007h,0ffh,03dh,003h,03eh,0ffh,03fh,003h	; b3b8  .:..;..<..=.>.?.
	defb 0ffh,040h,006h,0ffh,041h,003h,042h,043h,043h,0ffh,044h,005h,0ffh,045h,004h,0ffh	; b3c8  .@..A.BCC.D..E..
	defb 046h,003h,047h,0ffh,048h,003h,049h,049h,0ffh,04ah,003h,04bh,0ffh,04ch,003h,0ffh	; b3d8  F.G.H.II.J.K.L..
	defb 049h,004h,0ffh,04dh,003h,0ffh,04eh,003h,0ffh,04fh,004h,0ffh,050h,003h,0ffh,051h	; b3e8  I..M..N..O..P..Q
	defb 003h,052h,052h,0ffh,053h,003h,0ffh,054h,003h,055h,0ffh,056h,003h,0ffh,057h,003h	; b3f8  .RR.S..T.U.V..W.
	defb 0ffh,058h,003h,0ffh,059h,003h,0ffh,05ah,004h,05bh,05ch,05ch,0ffh,05dh,003h,05eh	; b408  .X..Y..Z.[\\.].^
	defb 0ffh,05fh,005h,0ffh,060h,00fh,0ffh,061h,003h,062h,0ffh,063h,012h,064h,0ffh,065h	; b418  ._..`..a.b.c.d.e
	defb 003h,066h,0ffh,067h,003h,068h,068h,0ffh,069h,003h,06ah,06ah,06bh,0ffh,06ch,01ah	; b428  .f.g.hh.i.jjk.l.
	defb 0ffh,06dh,003h,0ffh,06eh,004h,06fh,0ffh,070h,018h,071h,071h,0ffh,072h,003h,0ffh	; b438  .m..n.o.p.qq.r..
	defb 073h,003h,0ffh,074h,003h,0ffh,075h,007h,0ffh,076h,003h,0ffh,077h,007h,0ffh,078h	; b448  s..t..u..v..w..x
	defb 003h,0ffh,079h,017h	; b458

; ----------------------------------------------------------------------
; DATOS trozos_nivel_9: 122 trozos de columna de 11 bytes: 44 letras de dos
;   bits. 5x repite la letra x
;   0xb45c..0xb8f6  (1178 bytes)
DATA_trozos_nivel_9:
	defb 053h,002h,0ech,00eh,053h,009h,0eeh,0aeh,053h,009h,0ech,00eh,053h,005h,0c0h,00fh	; b45c  S...S...S...S...
	defb 053h,002h,0ech,00eh,053h,002h,0c0h,050h,002h,0c0h,00fh,053h,002h,0ech,00eh,053h	; b46c  S...S..P...S...S
	defb 002h,0c0h,0eah,0c0h,0c0h,00fh,053h,002h,0ech,00eh,053h,002h,0c0h,0ffh,0c0h,0ech	; b47c  ......S...S.....
	defb 00fh,053h,002h,0fch,050h,004h,0ffh,0c0h,0fch,003h,053h,008h,0c0h,0ffh,003h,0c0h	; b48c  .S..P.....S.....
	defb 0ffh,050h,005h,01fh,0c0h,0ffh,003h,0c0h,0ebh,000h,053h,005h,0c0h,0ffh,003h,0c0h	; b49c  .P........S.....
	defb 0ffh,000h,0fch,050h,005h,0ffh,003h,0c0h,0ffh,000h,0fch,00fh,0ffh,0fch,003h,0aah	; b4ac  ...P............
	defb 0abh,003h,0c0h,0ffh,000h,0fch,00fh,0ffh,0fch,003h,050h,002h,003h,0c0h,0ffh,000h	; b4bc  ..........P.....
	defb 0fch,00fh,0ffh,0fch,003h,003h,0ffh,003h,0c0h,050h,002h,0fch,00fh,0f0h,03ch,003h	; b4cc  .........P....<.
	defb 003h,003h,003h,0c0h,053h,002h,0fch,00fh,0f0h,03ch,003h,003h,003h,003h,0c0h,0ech	; b4dc  ....S....<......
	defb 050h,002h,00fh,0f0h,03ch,003h,003h,003h,003h,0c0h,0ech,00fh,053h,002h,0f0h,03ch	; b4ec  P...<.......S..<
	defb 003h,003h,003h,003h,0c0h,0fch,00fh,053h,002h,0f0h,03ch,003h,000h,003h,003h,0c0h	; b4fc  .......S..<.....
	defb 0b8h,00fh,050h,003h,03ch,003h,000h,003h,003h,0c0h,0fch,00fh,050h,003h,03ch,003h	; b50c  ..P.<.......P.<.
	defb 053h,002h,003h,0c0h,0fch,00fh,050h,003h,03ch,050h,002h,003h,003h,0c0h,0ech,00fh	; b51c  S.....P.<P......
	defb 002h,053h,002h,0fch,050h,002h,003h,003h,0c0h,0fch,00fh,002h,053h,002h,0feh,0aah	; b52c  .S..P.......S...
	defb 0ach,003h,003h,0c0h,0b8h,00fh,050h,002h,07fh,053h,002h,0fch,003h,003h,0c0h,0fch	; b53c  ......P..S......
	defb 00fh,050h,002h,070h,050h,002h,03ch,003h,003h,0c0h,0ech,00fh,053h,004h,0f0h,03ch	; b54c  .P.pP.<.....S..<
	defb 003h,003h,0c0h,0b8h,050h,006h,03ch,003h,003h,0c0h,0ech,00fh,053h,005h,0fch,003h	; b55c  ....P.<.....S...
	defb 003h,0c0h,000h,00fh,0feh,052h,004h,0ach,003h,003h,0c0h,000h,00fh,0fch,050h,005h	; b56c  .....R........P.
	defb 003h,003h,0c0h,00fh,0ffh,0fch,050h,005h,003h,003h,0fch,00eh,0aah,0ach,00fh,0afh	; b57c  ......P.........
	defb 050h,003h,003h,003h,0fch,050h,002h,0fch,00fh,053h,003h,0f0h,003h,003h,0feh,0bah	; b58c  P....P...S......
	defb 0c0h,0fch,00eh,052h,003h,0b0h,003h,003h,0c0h,000h,0c0h,0fch,00fh,053h,003h,0f0h	; b59c  ...R.........S..
	defb 003h,003h,0c0h,0c0h,0c0h,0fch,00fh,053h,003h,0f0h,003h,003h,0c0h,0c0h,0c0h,0fch	; b5ac  .......S........
	defb 050h,004h,0f0h,003h,003h,0c0h,0c0h,0c0h,053h,004h,0c0h,0f0h,003h,003h,0c0h,0c0h	; b5bc  P.......S.......
	defb 0c0h,050h,002h,053h,002h,0c0h,0f0h,003h,003h,0c0h,0c0h,0c0h,050h,002h,0ffh,0c0h	; b5cc  .P.S........P...
	defb 0c0h,0f0h,003h,003h,0c0h,0c0h,053h,002h,0c0h,0ffh,0c0h,0c0h,0f0h,003h,003h,0c0h	; b5dc  ......S.........
	defb 0c0h,0eah,0aah,0c0h,050h,002h,0c0h,0f0h,003h,003h,0c0h,0c0h,050h,003h,0ffh,0c0h	; b5ec  ....P.......P...
	defb 0c0h,0f0h,003h,003h,0c0h,0c0h,053h,004h,0c0h,0c0h,0f0h,003h,003h,0c0h,0c0h,053h	; b5fc  ......S........S
	defb 005h,0c0h,0f0h,003h,003h,0c0h,0c0h,0fch,050h,005h,0f0h,003h,003h,0c0h,0c0h,0f8h	; b60c  ........P.......
	defb 00bh,053h,004h,0f0h,003h,003h,0c0h,0c0h,0f8h,00bh,0c0h,050h,002h,00fh,0f0h,003h	; b61c  .S.........P....
	defb 003h,0c0h,0c0h,0f8h,00bh,053h,002h,0fch,00fh,0f0h,003h,003h,0c0h,0c0h,0fch,050h	; b62c  .....S.........P
	defb 002h,00eh,0ach,00fh,0f0h,003h,003h,0c0h,0c0h,0fch,050h,002h,00fh,0fch,00fh,0f0h	; b63c  ..........P.....
	defb 000h,003h,0c0h,0c0h,053h,002h,0fch,00fh,0fch,00fh,0f0h,000h,003h,0c0h,0c0h,053h	; b64c  ....S..........S
	defb 002h,0fch,00fh,0fch,00fh,0fah,0abh,003h,0c0h,0c0h,050h,002h,0fch,050h,002h,00fh	; b65c  ..........P..P..
	defb 053h,002h,003h,0c0h,0c0h,050h,002h,0fch,050h,004h,0ffh,003h,0c0h,053h,002h,0c0h	; b66c  S....P..P....S..
	defb 053h,002h,0fch,050h,002h,0ffh,003h,0c0h,000h,001h,0c0h,0feh,0aah,0afh,0ffh,0c0h	; b67c  S..P............
	defb 0ffh,003h,0c0h,053h,002h,0c0h,053h,004h,0c0h,0ffh,003h,0c0h,0ffh,0c0h,000h,0fch	; b68c  ...S..S.........
	defb 050h,002h,0ffh,0c0h,0ebh,003h,0c0h,0eah,0c0h,0ebh,0abh,0aah,0c0h,0eah,0c0h,0ffh	; b69c  P...............
	defb 003h,0c0h,0ffh,0c0h,0fch,050h,003h,0ffh,0c0h,0ebh,003h,053h,002h,0c0h,0fch,00fh	; b6ac  .....P.....S....
	defb 0ffh,0c0h,0aah,080h,0ffh,003h,0c0h,050h,002h,0fch,00ch,000h,0c0h,0ffh,0c0h,0ffh	; b6bc  .......P........
	defb 003h,053h,003h,0fch,00ch,000h,0c0h,0ffh,0c0h,0ffh,003h,0ffh,000h,003h,0fch,00ch	; b6cc  .S..............
	defb 000h,0c0h,0aah,080h,0ffh,003h,0ffh,000h,003h,0fch,00ch,000h,0c0h,050h,002h,0ffh	; b6dc  .............P..
	defb 003h,0ffh,003h,000h,07ch,00ch,000h,0c0h,050h,002h,0ffh,003h,0ffh,003h,000h,07ch	; b6ec  ....|...P......|
	defb 00ch,000h,0c0h,052h,002h,0ffh,003h,0ebh,003h,0ffh,0fch,00ch,000h,0c0h,053h,003h	; b6fc  ...R..........S.
	defb 003h,0ffh,003h,0ffh,0fch,00ch,000h,0c0h,050h,002h,00fh,003h,0ffh,003h,0ffh,0fch	; b70c  ........P.......
	defb 00fh,053h,003h,0fch,00fh,003h,0ffh,003h,0ffh,0fch,050h,004h,03ch,00fh,003h,0ffh	; b71c  .S........P.<...
	defb 003h,053h,005h,0c0h,03ch,00fh,003h,0ffh,050h,003h,003h,052h,002h,0c0h,03ch,00fh	; b72c  .S..<...P..R..<.
	defb 003h,0ffh,003h,0ffh,0fch,003h,053h,002h,0c0h,03ch,00fh,003h,0ffh,003h,0ffh,0fch	; b73c  ......S..<......
	defb 050h,002h,070h,000h,03ch,00fh,003h,0fch,050h,007h,03ch,00fh,003h,0ach,00ah,052h	; b74c  P.p.<...P.<....R
	defb 004h,0a0h,03fh,0fch,00fh,003h,0fch,00fh,050h,002h,001h,0ffh,0f0h,03fh,0fch,00fh	; b75c  ..?.....P....?..
	defb 003h,0fch,00fh,0fah,0aah,002h,0aah,0a0h,03fh,0fch,00fh,003h,0fch,00fh,0f0h,050h	; b76c  ........?......P
	defb 002h,003h,0f0h,03fh,0fch,00fh,003h,0fch,00fh,0f0h,02ah,0aah,0abh,0f0h,03fh,0fch	; b77c  ...?......*...?.
	defb 00fh,003h,0fch,00fh,0f0h,03fh,053h,002h,0f0h,03fh,0fch,00fh,0abh,0c0h,00fh,0f0h	; b78c  .....?S..?......
	defb 050h,004h,03fh,0fch,00fh,0ffh,0c0h,053h,007h,0fch,00fh,0ffh,0c0h,0ffh,0fah,052h	; b79c  P.?....S.......R
	defb 004h,0b0h,01ch,00fh,0ffh,0c0h,053h,006h,0f0h,01ch,000h,00fh,0c0h,0efh,0b0h,050h	; b7ac  ......S........P
	defb 005h,01fh,0fch,00fh,0c0h,0ffh,0f0h,03fh,053h,005h,0fch,00fh,0c0h,0fah,0f0h,030h	; b7bc  .......?S......0
	defb 050h,006h,00fh,0c0h,0ffh,0f0h,030h,03fh,053h,004h,0c0h,003h,0c0h,0ffh,0f0h,030h	; b7cc  P.....0?S......0
	defb 030h,050h,004h,0c0h,003h,0c0h,00fh,0f0h,030h,030h,050h,004h,0c0h,003h,0fch,00bh	; b7dc  0P......00P.....
	defb 0e0h,030h,030h,000h,053h,003h,0c0h,003h,0fch,00bh,0e0h,030h,030h,000h,0c0h,050h	; b7ec  .00.S......00..P
	defb 002h,0c0h,003h,0fch,00fh,0f0h,030h,030h,000h,0c0h,0eah,0c0h,0c0h,003h,0c0h,00fh	; b7fc  ......00........
	defb 0f0h,030h,000h,02fh,0c0h,0bfh,080h,0c0h,003h,0c0h,0ffh,0f0h,030h,000h,03fh,0c0h	; b80c  .0./........0.?.
	defb 0ffh,0c0h,0c0h,003h,0c0h,0c0h,030h,03ah,0b0h,02fh,0c0h,0eah,0c0h,0c0h,003h,0c0h	; b81c  ......0:./......
	defb 0c0h,030h,03fh,0f0h,03fh,0c0h,0ffh,0c0h,0fch,003h,0c0h,0c0h,030h,050h,002h,03fh	; b82c  .0?.?.......0P.?
	defb 0c0h,0ffh,0c0h,03ch,003h,0c0h,0c0h,03fh,053h,003h,0c0h,0ffh,0c0h,0fch,003h,0c0h	; b83c  ...<...?S.......
	defb 0c0h,050h,003h,03fh,0c0h,0ffh,0c0h,0c0h,003h,0c0h,0f0h,03fh,053h,003h,0c0h,0ffh	; b84c  .P.?.......?S...
	defb 0c0h,0c0h,003h,0c0h,0f0h,03fh,0c0h,050h,003h,0ffh,0c0h,0c0h,003h,0c0h,0f0h,03fh	; b85c  .....?.P.......?
	defb 0c0h,052h,004h,080h,0c3h,0ffh,0c0h,0f0h,03fh,0c0h,053h,004h,0c0h,053h,002h,0c0h	; b86c  .R......?.S..S..
	defb 0f0h,03ah,0c0h,0eah,0ach,050h,004h,07fh,0c0h,0f0h,050h,002h,0ffh,0fch,050h,004h	; b87c  .:...P....P...P.
	defb 07fh,0c0h,0fch,00ah,0aah,0ffh,0fch,050h,004h,07fh,0c0h,0fch,00fh,053h,002h,0fch	; b88c  .......P.....S..
	defb 050h,004h,0ffh,0c0h,0fch,00fh,053h,002h,0fch,050h,004h,001h,0c0h,0fch,00fh,053h	; b89c  P.....S..P.....S
	defb 007h,001h,0c0h,0fch,00fh,053h,004h,0c0h,050h,002h,001h,0c0h,0fch,00fh,053h,004h	; b8ac  .....S..P.....S.
	defb 0c0h,053h,003h,0c0h,0fch,00fh,053h,004h,0c0h,000h,053h,002h,0c0h,0fch,00fh,053h	; b8bc  .S....S...S....S
	defb 004h,0feh,0c0h,0efh,0ffh,0c0h,0fch,050h,003h,053h,002h,0feh,0c0h,0efh,0ffh,0c0h	; b8cc  .......P.S......
	defb 0feh,052h,002h,080h,053h,002h,0feh,0c0h,0efh,0ffh,0c0h,050h,004h,053h,002h,0feh	; b8dc  .R..S......P.S..
	defb 0c0h,0efh,053h,008h,0feh,0c0h,0efh,0ffh,050h,000h	; b8ec  ..S.....P.

; ----------------------------------------------------------------------
; DATOS enemigos_nivel_9: 63, en cuatro listas: fila, columna, tipo y golpes
;   con manera de moverse; FF, valor y cuantos
;   0xb8f6..0xb9cd  (215 bytes)
DATA_enemigos_nivel_9:
	defb 03fh,026h,026h,001h,019h,024h,011h,01dh,01dh,01fh,0ffh,002h,003h,019h,008h,013h	; b8f6  ?&&..$..........
	defb 001h,009h,009h,014h,01bh,009h,01fh,027h,006h,027h,027h,028h,018h,01ah,01ch,01eh	; b906  .......'.''(....
	defb 020h,022h,024h,018h,01ah,01ch,01eh,020h,022h,024h,018h,01ah,01ch,01eh,020h,022h	; b916   "$.... "$.... "
	defb 024h,018h,01ah,01ch,01eh,020h,022h,024h,018h,01ah,01ch,01eh,020h,022h,024h,023h	; b926  $.... "$.... "$#
	defb 02eh,034h,060h,064h,084h,0beh,0e2h,0e8h,0f2h,014h,01ah,020h,042h,088h,098h,0aeh	; b936  .4`d....... B...
	defb 0d0h,0d6h,0e4h,000h,01ah,03eh,09ah,09eh,0a0h,0a6h,0d2h,0ffh,0f0h,007h,0ffh,0f4h	; b946  .....>..........
	defb 007h,0ffh,0f8h,007h,0ffh,0fch,007h,0ffh,000h,007h,03ch,0ffh,084h,006h,034h,038h	; b956  ..........<...48
	defb 054h,0ffh,019h,003h,085h,085h,035h,0ffh,085h,004h,03ah,086h,086h,056h,086h,056h	; b966  T.....5...:..V.V
	defb 036h,086h,0aeh,0ffh,0a2h,005h,0aeh,0a6h,092h,0aeh,0a2h,0aeh,092h,0a6h,092h,09ah	; b976  6...............
	defb 092h,09ah,092h,09ah,092h,0a6h,092h,0aeh,0a2h,0aeh,092h,0a6h,0afh,0ffh,0a3h,005h	; b986  ................
	defb 0afh,087h,0ffh,005h,006h,0ffh,01dh,003h,0ffh,06dh,003h,005h,005h,01dh,0ffh,005h	; b996  .........m......
	defb 004h,01dh,005h,005h,01dh,005h,01dh,01dh,005h,0ffh,02bh,006h,00bh,02bh,01dh,0ffh	; b9a6  ..........+..+..
	defb 02bh,003h,01dh,00bh,01dh,01fh,01dh,01fh,01dh,01fh,01dh,02bh,01dh,0ffh,02bh,003h	; b9b6  +..........+..+.
	defb 01dh,00bh,0ffh,02bh,006h,00bh,005h	; b9c6

; ----------------------------------------------------------------------
; DATOS columnas_nivel_10: Que trozo va en cada una de las 480 columnas; FF,
;   trozo y cuantas veces
;   0xb9cd..0xb9f2  (37 bytes)
DATA_columnas_nivel_10:
	defb 0ffh,000h,00eh,001h,0ffh,000h,00fh,0ffh,002h,003h,0ffh,003h,003h,0ffh,004h,003h	; b9cd  ................
	defb 0ffh,005h,00ch,0ffh,004h,003h,0ffh,003h,003h,0ffh,006h,003h,0ffh,007h,021h,0ffh	; b9dd  ..............!.
	defb 007h,0ffh,0ffh,007h,084h	; b9ed

; ----------------------------------------------------------------------
; DATOS trozos_nivel_10: 8 trozos de columna de 11 bytes: 44 letras de dos
;   bits. 5x repite la letra x
;   0xb9f2..0xba17  (37 bytes)
DATA_trozos_nivel_10:
	defb 053h,002h,0ech,00eh,053h,009h,0eeh,0aeh,053h,009h,0fch,050h,007h,003h,053h,00ah	; b9f2  S...S...S..P..S.
	defb 003h,0c0h,050h,009h,003h,0c0h,050h,007h,053h,00bh,0c0h,000h,003h,053h,007h,0feh	; ba02  ..P...P.S....S..
	defb 0c0h,0efh,0ffh,050h,000h	; ba12

; ----------------------------------------------------------------------
; DATOS enemigos_nivel_10: 37, en cuatro listas: fila, columna, tipo y golpes
;   con manera de moverse; FF, valor y cuantos
;   0xba17..0xba9c  (133 bytes)
DATA_enemigos_nivel_10:
	defb 025h,001h,0ffh,00bh,003h,0ffh,00dh,005h,0ffh,00fh,007h,0ffh,011h,006h,0ffh,013h	; ba17  %...............
	defb 005h,0ffh,015h,003h,0ffh,017h,003h,019h,019h,01bh,001h,048h,054h,058h,05ch,050h	; ba27  ...........HTX\P
	defb 054h,058h,05ch,060h,04ch,050h,054h,058h,05ch,060h,064h,04eh,052h,056h,05ah,05eh	; ba37  TX\`LPTX\`dNRVZ^
	defb 062h,050h,054h,058h,05ch,060h,052h,058h,05eh,054h,058h,05ch,056h,05ah,058h,068h	; ba47  bPTX\`RX^TX\VZXh
	defb 024h,094h,090h,094h,090h,0b0h,098h,0b0h,090h,0a4h,098h,098h,094h,098h,098h,0a4h	; ba57  $...............
	defb 0b0h,0b4h,098h,098h,0b4h,0b0h,090h,0ffh,098h,003h,090h,0b0h,090h,0b0h,0ffh,0a0h	; ba67  ................
	defb 005h,074h,024h,088h,02fh,02ah,02fh,02ah,02ah,028h,02ah,02ah,025h,028h,028h,02fh	; ba77  .t$./*/**(**%((/
	defb 028h,028h,025h,02ah,02ah,028h,028h,0ffh,02ah,003h,0ffh,028h,003h,0ffh,02ah,004h	; ba87  ((%**((.*..(..*.
	defb 0ffh,028h,005h,000h,088h	; ba97

; ======================================================================
; CODIGO 0xba9c..0xbb27  (139 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== MUSICA Y SONIDOS =====
; ----------------------------------------------------------------------
musica:		; Un paso: cinco voces, tres canales
	ld a,0b8h		;ba9c   ; mezclador: tono en los tres canales, sin ruido
	ld (0eee7h),a		;ba9e   ; el mezclador
	sub a			;baa1
	ld (0eee8h),a		;baa2   ; los tres volumenes, a cero
	ld (0eee9h),a		;baa5   ; el volumen del canal B
	ld (0eeeah),a		;baa8   ; el volumen del canal C
	ld ix,0eeebh		;baab   ; la primera de las cinco voces
	ld b,005h		;baaf   ; cinco voces
musica_voz:
	push bc			;bab1
	ld a,(ix+000h)		;bab2   ; las marcas de la voz
	and a			;bab5
	jr z,musica_otra		;bab6   ; callada
	dec (ix+00ah)		;bab8   ; lo que queda del paso
	jr nz,musica_suena		;babb
	ld a,(ix+003h)		;babd   ; cuadros por paso
	ld (ix+00ah),a		;bac0   ; cuadros que faltan del paso
	inc (ix+008h)		;bac3   ; un paso mas
	ld a,(ix+008h)		;bac6
	cp (ix+009h)		;bac9   ; lo que dura la nota
	call z,siguiente_nota		;bacc   ; la nota siguiente
musica_suena:
	call volumen_de_la_voz		;bacf   ; su volumen
	call al_canal		;bad2   ; y al canal que le toca: la ultima voz que escribe es la que se oye
musica_apagandose:
	bit 2,(ix+000h)		;bad5   ; se esta apagando?
	jr z,musica_otra		;bad9
	ld a,(ix+010h)		;badb   ; a que ritmo se apaga
	add a,(ix+011h)		;bade   ; cada tanto...
	ld (ix+011h),a		;bae1
	jr nc,musica_otra		;bae4
	dec (ix+001h)		;bae6   ; ...un punto menos de volumen
	jr nz,musica_otra		;bae9
	inc (ix+001h)		;baeb   ; pero sin llegar a cero
musica_otra:
	ld de,00016h		;baee
	add ix,de		;baf1
	pop bc			;baf3
	djnz musica_voz		;baf4
	ld hl,0eee0h		;baf6   ; los once registros, al PSG
	sub a			;baf9
musica_registro:
	ld e,(hl)			;bafa
	call 00093h		;bafb   ; BIOS WRTPSG - Writes data to PSG-register
	inc hl			;bafe
	inc a			;baff
	cp 00bh		;bb00
	jr nz,musica_registro		;bb02
	ret			;bb04
siguiente_nota:
	ld e,(ix+005h)		;bb05   ; por donde va la partitura
	ld d,(ix+006h)		;bb08   ; por donde va, la parte alta
	dec de			;bb0b
lee_partitura:		; Cada orden vuelve aqui: 0xBB1B mete la direccion en la pila
	inc de			;bb0c
	ld a,(de)			;bb0d
	bit 7,a		;bb0e   ; menos de 80: una nota
	jp z,nota		;bb10   ; la nota
	cp 0dfh		;bb13   ; de DF en adelante, una duracion
	jp nc,nota_dura		;bb15
	inc de			;bb18
	res 7,a		;bb19   ; 80 a 8D: una orden
	ld hl,lee_partitura		;bb1b
	push hl			;bb1e
	ld bc,0bb27h		;bb1f
	call palabra_de_la_tabla		;bb22   ; su rutina
	ld a,(de)			;bb25   ; lo que lleva detras
	jp (hl)			;bb26

; ----------------------------------------------------------------------
; DATOS ordenes_de_la_musica: Catorce, de la 80 a la 8D
;   0xbb27..0xbb43  (28 bytes)
DATA_ordenes_de_la_musica:
	defw 0bb43h,0bb4ah,0bb51h,0bb71h,0bb5ah,0bb5eh,0bba9h	; bb27
	defw 0bb65h,0bb69h,0bb6dh,0bb75h,0bb7ch,0bb9dh,0bbadh	; bb35

; ======================================================================
; CODIGO 0xbb43..0xbcf5  (434 bytes)
; ======================================================================


orden_salta:		; 80: sigue en otra direccion
	ld l,a			;bb43
	inc de			;bb44   ; el byte alto de la direccion
	ld a,(de)			;bb45
	ld h,a			;bb46
	ex de,hl			;bb47   ; DE, donde hay que seguir leyendo
	dec de			;bb48   ; uno atras: la vuelta suma uno
	ret			;bb49
orden_repite:		; 81: salta mientras le queden veces
	dec (ix+00dh)		;bb4a   ; las repeticiones que quedan
	jr nz,orden_salta		;bb4d
	inc de			;bb4f
	ret			;bb50
orden_acaba:		; 82: la voz calla
	ld (ix+000h),000h		;bb51   ; las marcas de la voz
	pop hl			;bb55   ; fuera las dos vueltas que hay en la pila
	pop hl			;bb56
	jp musica_apagandose		;bb57
orden_envolvente:		; 84
	ld (ix+002h),a		;bb5a   ; su envolvente
	ret			;bb5d
orden_transporta:		; 85: sube o baja las notas
	add a,(ix+007h)		;bb5e   ; el transporte
	ld (ix+007h),a		;bb61
	ret			;bb64
orden_veces:		; 87: cuantas veces repite 81
	ld (ix+00dh),a		;bb65   ; las repeticiones que quedan
	ret			;bb68
orden_ruido:		; 88: el tono del ruido
	ld (ix+015h),a		;bb69   ; el tono del ruido
	ret			;bb6c
orden_marcas:		; 89
	ld (ix+000h),a		;bb6d   ; las marcas de la voz
	ret			;bb70
orden_volumen:		; 83
	ld (ix+001h),a		;bb71   ; su volumen
	ret			;bb74
orden_avisa:		; 8A: avisa al juego. La melodia de GAME OVER, cuando acaba
	ld a,001h		;bb75
	ld (0ef59h),a		;bb77   ; aviso de que la melodia ha acabado
	dec de			;bb7a   ; no lleva nada detras
	ret			;bb7b
orden_pasos_de_tono:		; 8B: cada tantas notas cambia el transporte, segun una tabla
	ld c,a			;bb7c
	inc de			;bb7d
	ld a,(de)			;bb7e
	ld b,a			;bb7f
	dec (ix+013h)		;bb80   ; cuantas faltan
	ret nz			;bb83
	ld l,(ix+014h)		;bb84   ; por donde va la tabla
	ld a,l			;bb87
	add a,002h		;bb88
	ld (ix+014h),a		;bb8a   ; por donde va la tabla de tonos
	ld h,000h		;bb8d
	add hl,bc			;bb8f
	ld a,(hl)			;bb90
	add a,(ix+007h)		;bb91   ; se suma a lo que haya
	ld (ix+007h),a		;bb94
	inc hl			;bb97
	ld a,(hl)			;bb98   ; y cuantas hasta el siguiente
	ld (ix+013h),a		;bb99   ; notas hasta el cambio de tono
	ret			;bb9c
orden_apaga:		; 8C: que se vaya apagando a esa velocidad
	ld (ix+010h),a		;bb9d   ; a que ritmo se apaga
	ld (ix+011h),000h		;bba0   ; la cuenta para apagarse
	set 2,(ix+000h)		;bba4
	ret			;bba8
orden_canal:		; 86. No la usa ninguna partitura
	ld (ix+004h),a		;bba9   ; su canal
	ret			;bbac
orden_pasos_de_tono_empieza:		; 8D: la tabla, desde el principio
	ld (ix+013h),001h		;bbad   ; notas hasta el cambio de tono
	ld (ix+014h),000h		;bbb1   ; por donde va la tabla de tonos
	dec de			;bbb5
	ret			;bbb6
nota:
	inc de			;bbb7
	exx			;bbb8
	and a			;bbb9   ; 0: silencio
	ld h,a			;bbba
	ld l,a			;bbbb
	jr z,nota_guarda		;bbbc
	add a,(ix+007h)		;bbbe   ; la suma del transporte
	ld d,000h		;bbc1
nota_octava:
	cp 00dh		;bbc3   ; doce por octava
	jr c,nota_periodo		;bbc5
	inc d			;bbc7
	sub 00ch		;bbc8
	jr nota_octava		;bbca
nota_periodo:
	ld bc,palabra_de_la_tabla_2		;bbcc   ; el periodo de la octava mas baja
	call palabra_de_la_tabla		;bbcf   ; de la tabla
	ld b,d			;bbd2
	rrc d		;bbd3
	jr z,nota_guarda		;bbd5   ; es esa
nota_sube:
	srl h		;bbd7   ; la mitad por cada octava
	rr l		;bbd9
	djnz nota_sube		;bbdb
nota_guarda:
	ld (ix+00fh),h		;bbdd   ; el periodo, la parte alta
	ld (ix+00eh),l		;bbe0   ; el periodo
	exx			;bbe3
	ld a,(de)			;bbe4
nota_dura:
	sub 0e0h		;bbe5   ; E0 en adelante: trae su duracion
	ld c,(ix+00bh)		;bbe7   ; si no, la de la nota anterior
	ld b,000h		;bbea
	ld (ix+008h),b		;bbec   ; los pasos dados
	ld (ix+012h),b		;bbef   ; por donde va la envolvente
	jr c,nota_apunta		;bbf2   ; no la trae
	ld hl,0bd38h		;bbf4   ; quince duraciones
	ld c,a			;bbf7
	add hl,bc			;bbf8
	ld c,(hl)			;bbf9
	inc de			;bbfa
nota_apunta:
	ld (ix+006h),d		;bbfb   ; por donde va, la parte alta
	ld (ix+005h),e		;bbfe   ; por donde va la partitura
	ld (ix+009h),c		;bc01   ; los pasos de la nota
	ld (ix+00bh),c		;bc04   ; la duracion de antes
	ld a,(ix+003h)		;bc07   ; cuadros por paso
	ld (ix+00ah),a		;bc0a   ; cuadros que faltan del paso
	ret			;bc0d
volumen_de_la_voz:
	ld a,(ix+002h)		;bc0e   ; su envolvente
	add a,a			;bc11
	jp z,volumen_fijo		;bc12   ; sin envolvente
	ld hl,0bd45h		;bc15   ; su tabla
	ld c,a			;bc18
	ld b,000h		;bc19
	add hl,bc			;bc1b
	ld e,(hl)			;bc1c
	inc hl			;bc1d
	ld d,(hl)			;bc1e
	ld l,(ix+012h)		;bc1f   ; por que punto va
	ld h,b			;bc22
	add hl,de			;bc23
	bit 7,(hl)		;bc24   ; el bit 7 cierra: se queda en el ultimo
	jr nz,envolvente_quieta		;bc26
	inc (ix+012h)		;bc28   ; por donde va la envolvente
	jr envolvente_resta		;bc2b
envolvente_quieta:
	dec hl			;bc2d
envolvente_resta:
	ld a,(hl)			;bc2e
	cpl			;bc2f   ; 15 menos el valor
	add a,010h		;bc30
	ld b,a			;bc32
	ld a,(ix+001h)		;bc33   ; su volumen
	sub b			;bc36   ; se resta al volumen de la voz
	jr nc,volumen_apunta		;bc37
	sub a			;bc39   ; no baja de cero
volumen_apunta:
	ld (ix+00ch),a		;bc3a   ; el volumen que suena
	ret			;bc3d
volumen_fijo:
	ld a,(ix+001h)		;bc3e   ; su volumen
	jr volumen_apunta		;bc41
al_canal:
	ld b,(ix+000h)		;bc43   ; las marcas de la voz
	ld e,(ix+00eh)		;bc46   ; el periodo
	ld d,(ix+00fh)		;bc49   ; el periodo, la parte alta
	ld a,e			;bc4c   ; un periodo cero es silencio
	or d			;bc4d
	jr nz,al_canal_suena		;bc4e
	ld (ix+00ch),a		;bc50   ; el volumen que suena
al_canal_suena:
	ld c,(ix+004h)		;bc53   ; su canal
	bit 1,b		;bc56   ; lleva ruido?
	ld b,000h		;bc58
	jr z,al_canal_volumen		;bc5a
	ld a,(ix+015h)		;bc5c   ; el tono del ruido
	ld (0eee6h),a		;bc5f   ; el ruido
	ld a,0a8h		;bc62   ; ruido solo en el canal B, y los tres tonos
	ld (0eee7h),a		;bc64   ; el mezclador
al_canal_volumen:
	ld hl,0eee8h		;bc67   ; los tres volumenes
	add hl,bc			;bc6a
	ld a,(ix+00ch)		;bc6b   ; el volumen que suena
	ld (hl),a			;bc6e
	sla c		;bc6f   ; dos registros por canal
	ld hl,0eee0h		;bc71   ; copia de los registros del PSG
	add hl,bc			;bc74
	ld (hl),e			;bc75
	inc hl			;bc76
	ld (hl),d			;bc77
	ret			;bc78

; ----------------------------------------------------------------------
; ===== PEDIR SONIDOS =====
; ----------------------------------------------------------------------
calla_todo:
	sub a			;bc79
	ld (0eee0h),a		;bc7a   ; copia de los registros del PSG
calla_voces:
	push ix		;bc7d
	ld ix,0eeebh		;bc7f   ; la primera de las cinco voces
	ld de,00016h		;bc83   ; 22 bytes por voz
	ld b,005h		;bc86
	sub a			;bc88
calla_voz:
	ld (ix+000h),a		;bc89   ; las marcas de la voz
	add ix,de		;bc8c
	djnz calla_voz		;bc8e
	pop ix		;bc90
	ld a,007h		;bc92   ; y el mezclador, cerrado
	ld e,0bfh		;bc94
	jp 00093h		;bc96   ; BIOS WRTPSG - Writes data to PSG-register
suena:		; A: 1 la musica, 2 el laser, 3 la portada, 4 un golpe o estallido, 5 GAME OVER, 6 el escudo, 7 un golpe con escudo
	push bc			;bc99
	push hl			;bc9a
	push de			;bc9b
	push ix		;bc9c
	di			;bc9e   ; que la musica no lo pille a medias
	call suena_ya		;bc9f   ; con todo guardado: se puede pedir desde cualquier sitio
	ei			;bca2   ; y sigue la musica
	pop ix		;bca3
	pop de			;bca5
	pop hl			;bca6
	pop bc			;bca7
	ret			;bca8
suena_ya:
	ld bc,0bd28h		;bca9
	call palabra_de_la_tabla		;bcac   ; de la tabla
	ld b,(hl)			;bcaf   ; cuantas voces
	inc hl			;bcb0
suena_voz:
	ld a,(hl)			;bcb1
	inc hl			;bcb2
	push hl			;bcb3
	ld d,a			;bcb4   ; 22 bytes por voz: por 2, por 2, mas uno, por 2, mas uno y por 2
	add a,a			;bcb5
	add a,a			;bcb6
	add a,d			;bcb7
	add a,a			;bcb8
	add a,d			;bcb9
	add a,a			;bcba
	ld e,a			;bcbb
	ld d,000h		;bcbc
	ld hl,0eeebh		;bcbe   ; la primera de las cinco voces
	add hl,de			;bcc1
	push hl			;bcc2
	pop ix		;bcc3
	ex de,hl			;bcc5
	pop hl			;bcc6
	ld a,(hl)			;bcc7   ; si pide callarla
	and a			;bcc8
	jr z,suena_calla		;bcc9
	ld a,(de)			;bccb
	bit 6,a		;bccc   ; bit 6: a esta no se la interrumpe
	ret nz			;bcce
	ld a,b			;bccf
	ld bc,00007h		;bcd0
	ldir		;bcd3   ; marcas, volumen, envolvente, velocidad, canal y partitura
	ld b,a			;bcd5
	sub a			;bcd6   ; sin transporte
	ld (ix+007h),a		;bcd7   ; el transporte
	ld (ix+008h),a		;bcda   ; los pasos dados
	inc a			;bcdd   ; que empiece en el paso siguiente
	ld (ix+00ah),a		;bcde   ; cuadros que faltan del paso
	ld (ix+009h),a		;bce1   ; los pasos de la nota
suena_otra:
	djnz suena_voz		;bce4
	ret			;bce6
suena_calla:
	ld (de),a			;bce7
	inc hl			;bce8
	jr suena_otra		;bce9
palabra_de_la_tabla:		; HL = la palabra A de la tabla BC
	add a,a			;bceb   ; dos bytes por palabra
	ld h,000h		;bcec
	ld l,a			;bcee
	add hl,bc			;bcef
	ld a,(hl)			;bcf0   ; el byte bajo primero
	inc hl			;bcf1
	ld h,(hl)			;bcf2
palabra_de_la_tabla_2:
	ld l,a			;bcf3
	ret			;bcf4

; ----------------------------------------------------------------------
; DATOS periodos: Las doce notas de la octava mas baja
;   0xbcf5..0xbd0d  (24 bytes)
DATA_periodos:
	defw 007feh,0078eh,00720h,006bah,0065ah,005feh	; bcf5
	defw 005a8h,00556h,0050ah,004c2h,0047eh,0043ch	; bd01

; ----------------------------------------------------------------------
; DATOS ret_suelto: Un C9 (RET) al que no llega nadie
;   0xbd0d..0xbd0e  (1 bytes)
DATA_ret_suelto:
	defb 0c9h	; bd0d

; ======================================================================
; CODIGO 0xbd0e..0xbd2a  (28 bytes)
; ======================================================================


apaga_musica:
	di			;bd0e
	ld b,003h		;bd0f   ; las tres voces de la musica
	ld de,00016h		;bd11
	ld ix,0eeebh		;bd14   ; la primera de las cinco voces
apaga_voz:
	set 2,(ix+000h)		;bd18   ; bit 2: apagandose
	ld (ix+010h),030h		;bd1c   ; un punto menos cada cinco cuadros y pico
	ld (ix+011h),000h		;bd20   ; la cuenta para apagarse
	add ix,de		;bd24
	djnz apaga_voz		;bd26
	ei			;bd28
	ret			;bd29

; ----------------------------------------------------------------------
; DATOS lista_de_sonidos: Los siete. El 1 y el 3 son el mismo
;   0xbd2a..0xbd38  (14 bytes)
DATA_lista_de_sonidos:
	defw 0bd9eh,0bf38h,0bd9eh,0bf55h,0bf67h,0bfd9h,0bfedh	; bd2a

; ----------------------------------------------------------------------
; DATOS duraciones: De E0 a EE, en pasos
;   0xbd38..0xbd47  (15 bytes)
DATA_duraciones:
	defb 001h,002h,003h,004h,006h,008h,00ch,010h,018h,020h,030h,009h,012h,01ch,024h	; bd38  ......... 0...$

; ----------------------------------------------------------------------
; DATOS lista_de_envolventes
;   0xbd47..0xbd4d  (6 bytes)
DATA_lista_de_envolventes:
	defw 0bd4dh,0bd6bh,0bd93h	; bd47  -> DATA_envolventes 0xbd6b 0xbd93

; ----------------------------------------------------------------------
; DATOS envolventes: Tres curvas de volumen; 80 las cierra
;   0xbd4d..0xbd9e  (81 bytes)
DATA_envolventes:
	defb 008h,00ch,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh	; bd4d  ................
	defb 00fh,00eh,00eh,00eh,00dh,00dh,00dh,00ch,00ch,00ch,00bh,00bh,00ah,080h,00fh,00fh	; bd5d  ................
	defb 00eh,00eh,00dh,00dh,00ch,00ch,00ch,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00ah	; bd6d  ................
	defb 00ah,00ah,009h,009h,009h,008h,008h,008h,007h,007h,007h,006h,006h,006h,005h,005h	; bd7d  ................
	defb 004h,004h,003h,003h,000h,080h,00fh,00eh,00dh,00ch,00bh,00ah,008h,006h,004h,000h	; bd8d  ................
	defb 080h	; bd9d

; ----------------------------------------------------------------------
; DATOS musica_de_la_partida: Tres voces
;   0xbd9e..0xbf38  (410 bytes)
DATA_musica_de_la_partida:
	defb 003h,000h,001h,00fh,001h,006h,000h,0b7h,0bdh,001h,001h,00dh,002h,006h,001h,011h	; bd9e  ................
	defb 0beh,002h,001h,00fh,003h,006h,002h,0ffh,0beh,022h,0e6h,0e0h,01dh,022h,025h,029h	; bdae  ........."..."%)
	defb 0e7h,027h,0e6h,0e0h,01eh,022h,027h,02ah,0e7h,029h,0e6h,0e3h,027h,0e5h,028h,029h	; bdbe  .'..."'*.)..'.()
	defb 0e7h,0e7h,022h,0e6h,0e0h,01dh,022h,025h,029h,0e7h,027h,0e6h,0e0h,01eh,022h,027h	; bdce  .."..."%).'..."'
	defb 02ah,0e7h,029h,0e6h,0e3h,02dh,0e5h,030h,02eh,0e9h,02eh,0e9h,022h,0e6h,0e0h,01dh	; bdde  *.)..-.0...."...
	defb 022h,026h,029h,0e6h,0e2h,0e0h,025h,0edh,0e2h,0e0h,027h,0e7h,024h,0e5h,02ah,029h	; bdee  "&)...%...'.$.*)
	defb 0e9h,022h,0e7h,0e5h,01dh,01eh,0edh,0e2h,0e0h,024h,0e7h,0e5h,022h,021h,0e7h,01dh	; bdfe  .".......$.."!..
	defb 080h,0b7h,0bdh,087h,001h,01dh,0e6h,0e0h,019h,01dh,022h,022h,0e1h,02eh,022h,02eh	; be0e  ..........""..".
	defb 022h,02eh,022h,02eh,022h,0e6h,0e0h,01bh,01eh,022h,027h,0e1h,033h,027h,033h,027h	; be1e  "."."...."'.3'3'
	defb 033h,027h,033h,031h,030h,02eh,02ch,02eh,02ch,02ah,029h,081h,057h,0beh,02ah,029h	; be2e  3'310.,.,*).W.*)
	defb 027h,025h,027h,025h,024h,022h,029h,035h,030h,03ch,025h,035h,024h,035h,022h,035h	; be3e  '%'%$")50<%5$5"5
	defb 021h,035h,022h,035h,024h,035h,080h,013h,0beh,02dh,029h,02dh,029h,030h,029h,030h	; be4e  !5"5$5...-)-)0)0
	defb 029h,035h,029h,033h,029h,031h,029h,030h,029h,02eh,029h,02dh,029h,02eh,029h,030h	; be5e  )5)3)1)0).)-).)0
	defb 029h,02eh,029h,02eh,032h,035h,032h,02eh,029h,02eh,029h,02eh,032h,035h,032h,02eh	; be6e  ).).252.).).252.
	defb 029h,083h,00ah,087h,002h,03ah,0e0h,041h,03eh,041h,03ah,041h,03eh,041h,03ah,041h	; be7e  )....:.A>A:A>A:A
	defb 03eh,041h,03ah,041h,03eh,041h,081h,083h,0beh,087h,008h,036h,03dh,03ah,03dh,081h	; be8e  >A:A>A.....6=:=.
	defb 099h,0beh,087h,004h,038h,03fh,03ch,03fh,038h,042h,03ch,042h,081h,0a2h,0beh,087h	; be9e  ....8?<?8B<B....
	defb 008h,031h,038h,035h,038h,081h,0afh,0beh,087h,008h,03ah,041h,03eh,041h,081h,0b8h	; beae  .1858.....:A>A..
	defb 0beh,087h,008h,036h,03dh,03ah,03dh,081h,0c1h,0beh,087h,004h,03ch,043h,040h,043h	; bebe  ...6=:=.....<C@C
	defb 081h,0cah,0beh,087h,004h,03ch,046h,040h,046h,081h,0d3h,0beh,035h,041h,035h,041h	; bece  .....<F@F...5A5A
	defb 033h,041h,033h,041h,031h,041h,031h,041h,030h,041h,030h,041h,02eh,041h,02eh,041h	; bede  3A3A1A1A0A0A.A.A
	defb 02dh,041h,02dh,041h,02eh,041h,02eh,041h,030h,041h,030h,041h,083h,00dh,080h,011h	; beee  -A-A.A.A0A0A....
	defb 0beh,087h,044h,08dh,08bh,012h,0bfh,00dh,0e1h,019h,00dh,019h,081h,002h,0bfh,085h	; befe  ..D.............
	defb 008h,080h,0ffh,0beh,0fdh,004h,005h,004h,0feh,002h,002h,001h,0fdh,001h,005h,004h	; bf0e  ................
	defb 0f9h,004h,005h,004h,0feh,002h,004h,001h,0f8h,001h,001h,00ch,0fch,004h,002h,004h	; bf1e  ................
	defb 005h,004h,0fdh,004h,0fch,004h,006h,004h,0f9h,004h	; bf2e  ..........

; ----------------------------------------------------------------------
; DATOS sonido_laser: Voz 3, sobre la musica
;   0xbf38..0xbf55  (29 bytes)
DATA_sonido_laser:
	defb 001h,003h,041h,00fh,000h,001h,002h,041h,0bfh,08ch,040h,03ch,0e0h,086h,001h,03dh	; bf38  ..A....A..@<...=
	defb 089h,00dh,086h,002h,087h,008h,03dh,03eh,03fh,081h,04eh,0bfh,082h	; bf48  ......=>?.N..

; ----------------------------------------------------------------------
; DATOS sonido_golpe: Voz 4, con ruido
;   0xbf55..0xbf67  (18 bytes)
DATA_sonido_golpe:
	defb 002h,003h,000h,003h,043h,00fh,000h,001h,001h,060h,0bfh,08ch,060h,088h,018h,005h	; bf55  ....C....`..`...
	defb 0e8h,082h	; bf65

; ----------------------------------------------------------------------
; DATOS musica_game_over: Tres voces. Los primeros compases del Claro de luna,
;   en si bemol menor (el original va en do sostenido menor)
;   0xbf67..0xbfd9  (114 bytes)
DATA_musica_game_over:
	defb 003h,000h,001h,00fh,001h,005h,000h,080h,0bfh,001h,001h,00dh,002h,005h,001h,096h	; bf67  ................
	defb 0bfh,002h,001h,00dh,001h,005h,002h,0cah,0bfh,000h,0eeh,02dh,0ebh,0e2h,0eeh,0ebh	; bf77  ...........-....
	defb 0e2h,0e8h,02eh,0e6h,02bh,02dh,0e8h,0e6h,0e6h,026h,0eah,08ch,008h,026h,082h,087h	; bf87  ....+-...&...&..
	defb 008h,015h,0e3h,01ah,01dh,081h,098h,0bfh,016h,01ah,01dh,016h,01ah,01dh,016h,01bh	; bf97  ................
	defb 01fh,016h,01bh,01fh,015h,019h,01fh,015h,01ah,01dh,015h,01ah,01ch,013h,019h,01ch	; bfa7  ................
	defb 011h,015h,01ah,01dh,01ah,015h,01ah,015h,011h,015h,011h,015h,084h,001h,08ch,008h	; bfb7  ................
	defb 00eh,0eah,082h,01ah,0eah,018h,016h,0e8h,013h,015h,015h,00eh,0eah,08ch,008h,00eh	; bfc7  ................
	defb 08ah,082h	; bfd7

; ----------------------------------------------------------------------
; DATOS sonido_escudo
;   0xbfd9..0xbfed  (20 bytes)
DATA_sonido_escudo:
	defb 001h,004h,001h,00fh,000h,001h,002h,0e2h,0bfh,08ch,0ffh,087h,004h,036h,0e0h,03ah	; bfd9  .............6.:
	defb 081h,0e6h,0bfh,082h	; bfe9

; ----------------------------------------------------------------------
; DATOS sonido_golpe_con_escudo
;   0xbfed..0xc000  (19 bytes)
DATA_sonido_golpe_con_escudo:
	defb 002h,003h,000h,003h,041h,00fh,000h,001h,001h,0f8h,0bfh,08ch,0c0h,03ah,0e1h,039h	; bfed  ....A........:.9
	defb 03ah,0e5h,082h	; bffd
