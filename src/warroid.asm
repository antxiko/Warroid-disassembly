; ==========================================================================
; Warroid - ROM de 32 KB
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ----------------------------------------------------------------------
; DATOS cabecera: "AB" e INIT en 4012h
;   0x4000..0x4012  (18 bytes)
DATA_cabecera:
	defb 041h,042h,012h,040h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4000  AB.@............
	defb 0ffh,0ffh	; 4010

; ======================================================================
; CODIGO 0x4012..0x4170  (350 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL ARRANQUE Y LA PARTIDA =====
; ----------------------------------------------------------------------
inicio:
	call 00138h		;4012   ; BIOS RSLREG - Reads the primary slot register | que ranuras hay puestas
	rrca			;4015   ; la de este cartucho
	rrca			;4016
	and 003h		;4017
	ld c,a			;4019
	ld b,000h		;401a
	ld hl,0fcc1h		;401c   ; si esta ampliada
	add hl,bc			;401f
	or (hl)			;4020   ; con su bit 7
	jp p,pon_la_segunda_mitad		;4021   ; no lo esta
	ld c,a			;4024
	inc hl			;4025
	inc hl			;4026
	inc hl			;4027
	inc hl			;4028
	ld a,(hl)			;4029
	and 00ch		;402a   ; la subranura
	or c			;402c   ; todo junto
pon_la_segunda_mitad:
	ld h,080h		;402d   ; la pagina de 8000h
	call 00024h		;402f   ; BIOS ENASLT - Switches to specified slot and page definitively | en la misma ranura
	ld sp,0c100h		;4032   ; la pila, debajo de las variables
	xor a			;4035
	ld (0f3dbh),a		;4036   ; sin ruido al pulsar
	call registros_del_video_2		;4039   ; los registros del video
	call sprites_sueltos		;403c   ; los sprites
	call pon_la_interrupcion		;403f   ; la interrupcion
	call ajustes_de_fabrica_2		;4042   ; los ajustes de fabrica
	ld a,001h		;4045   ; uno solo
	ld (0c100h),a		;4047   ; cuantas personas juegan: 0, ninguna; 1 o 2
	ld hl,00000h		;404a   ; sin record
	xor a			;404d
	ld (0c107h),hl		;404e   ; el record
	ld (0c109h),a		;4051   ; el record, lo que pasa de 50000
	xor a			;4054
	ld (0ec5bh),a		;4055   ; si las escenas vienen de la cinta
	call pon_a_los_dos		;4058   ; los dos, en su sitio
	call dibuja_los_de_arriba		;405b   ; los de arriba
	call caracteres_de_fabrica		;405e   ; los caracteres
vuelta_del_programa:
	ld a,0ffh		;4061   ; en la portada se juega solo
	ld (0c114h),a		;4063   ; si es la demostracion
	inc a			;4066
	ld (0c10eh),a		;4067   ; en que escena se empieza
	call portada		;406a   ; la portada
	call aplica_los_ajustes		;406d   ; los ajustes elegidos
	xor a			;4070
	ld (0c114h),a		;4071   ; si es la demostracion
	ld a,(0c100h)		;4074   ; cuantas personas juegan: 0, ninguna; 1 o 2
	push af			;4077
	call empieza_el_azar		;4078   ; el azar
	call partida		;407b   ; la partida
	call pantalla_del_final		;407e   ; quien ha ganado
	pop af			;4081
	ld (0c100h),a		;4082   ; cuantas personas juegan: 0, ninguna; 1 o 2
	jp vuelta_del_programa		;4085   ; y otra vez
parate_aqui:		; nadie la llama
	jp parate_aqui		;4088   ; nadie la llama
partida:
	ld hl,00000h		;408b   ; cero puntos a los dos
	xor a			;408e
	ld (0c101h),hl		;408f   ; los puntos del azul, de diez en diez
	ld (0c103h),a		;4092   ; los puntos del azul, lo que pasa de 50000
	ld (0c104h),hl		;4095   ; los puntos del rojo, de diez en diez
	ld (0c106h),a		;4098   ; los puntos del rojo, lo que pasa de 50000
	ld hl,0c118h		;409b   ; en que cifra acabo la energia del que gano cada escena
	ld de,0c119h		;409e   ; en que cifra acabo la energia del que gano cada escena
	ld bc,0000fh		;40a1   ; y ninguna cifra apuntada
	ld (hl),0ffh		;40a4   ; que no es ninguna
	ldir		;40a6   ; 15 bytes
	ld a,(0c10eh)		;40a8   ; en que escena se empieza
	ld (0c10fh),a		;40ab   ; la escena; con el bit 7, una de las secretas
	inc a			;40ae
	ld (0c110h),a		;40af   ; el numero que se ve en el letrero
	call pinta_el_marcador		;40b2   ; el marcador
	ld a,003h		;40b5   ; el marcador, en medio
	ld (0c111h),a		;40b7   ; el marcador: 0, gana el rojo; 6, gana el azul
escena_nueva:
	ld a,(0c10fh)		;40ba   ; la escena; con el bit 7, una de las secretas
	bit 7,a		;40bd   ; una secreta
	jr z,escribe_su_numero		;40bf
	ld hl,04170h		;40c1   ; ??
	call escribe_un_letrero		;40c4   ; hl, donde y que
	jr cual_es		;40c7
escribe_su_numero:
	ld a,(0c110h)		;40c9   ; el numero que se ve en el letrero
	ld l,a			;40cc
	ld h,000h		;40cd
	ld de,01872h		;40cf   ; su sitio
	call dos_cifras		;40d2
	ld hl,01872h		;40d5
	ld de,0e94ah		;40d8   ; el numero de la escena, en la copia
	ld bc,00002h		;40db
	call del_video_a_la_RAM		;40de
cual_es:
	call lo_listo_que_es_2		;40e1   ; lo listo que es el ordenador
	ld a,(0c10fh)		;40e4   ; la escena; con el bit 7, una de las secretas
	bit 7,a		;40e7   ; una secreta
	jr z,de_las_dieciseis		;40e9
	and 00ch		;40eb   ; que cuatro se han ganado
	rrca			;40ed   ; entre cuatro
	rrca			;40ee
	dec a			;40ef
	and 003h		;40f0
	add a,010h		;40f2   ; detras de las dieciseis
	jp monta_la_escena		;40f4
de_las_dieciseis:
	and 00fh		;40f7
monta_la_escena:
	call trae_una_escena		;40f9   ; la trae
	call mete_la_escena		;40fc   ; y la mete por los lados
	call brillo_de_entrada		;40ff   ; el rotulo, con su brillo
	ld a,(0c100h)		;4102   ; cuantas personas juegan: 0, ninguna; 1 o 2
	dec a			;4105   ; con dos no hay ventaja
	jr nz,pelea		;4106
	ld a,(0c10fh)		;4108   ; la escena; con el bit 7, una de las secretas
	and a			;410b   ; la primera
	jr z,pelea		;410c
	and 08fh		;410e   ; cada dieciseis escenas
	jr nz,pelea		;4110
	ld a,002h		;4112   ; el azul recupera uno
	call mueve_el_marcador		;4114   ; a, quien ha ganado
pelea:
	ld hl,06037h		;4117   ; la musica
	call empieza_la_musica		;411a   ; hl, cual
	call combate		;411d   ; el combate
	call silencio		;4120   ; silencio
	ld hl,01800h		;4123
	ld de,0e8d8h		;4126   ; la pantalla entera, copiada
	ld bc,00080h		;4129   ; la parte de arriba, guardada
	call del_video_a_la_RAM		;412c
	ld a,002h		;412f
	call espera_larga		;4131   ; un momento
	call energia_a_puntos		;4134   ; la energia, a puntos
	push af			;4137
	ld a,002h		;4138
	call espera_larga		;413a   ; a, cuantas
	pop af			;413d
	call mueve_el_marcador		;413e   ; mueve el marcador
	ld a,002h		;4141
	call espera_larga		;4143   ; a, cuantas
	ld hl,01800h		;4146
	ld de,0e8d8h		;4149   ; la pantalla entera, copiada
	ld bc,00080h		;414c
	call del_video_a_la_RAM		;414f
	call saca_la_escena		;4152   ; la escena, fuera
	call escena_siguiente		;4155   ; cual viene
	ld a,(0c111h)		;4158   ; el marcador: 0, gana el rojo; 6, gana el azul
	and a			;415b   ; ha ganado el rojo
	ret z			;415c   ; ha ganado el rojo
	cp 006h		;415d   ; si no llega a la otra punta
	jp c,escena_nueva		;415f
	ld a,(0c100h)		;4162   ; cuantas personas juegan: 0, ninguna; 1 o 2
	cp 001h		;4165
	ret nz			;4167   ; ha ganado el azul: con dos, se acabo
	ld a,006h		;4168   ; con uno, se sigue desde ahi
	ld (0c111h),a		;416a   ; el marcador: 0, gana el rojo; 6, gana el azul
	jp escena_nueva		;416d

; ----------------------------------------------------------------------
; DATOS letrero_desconocido: "??"
;   0x4170..0x4177  (7 bytes)
DATA_letrero_desconocido:
	defb 04ah,0e9h,02fh,02fh,0ffh,0ffh,0ffh	; 4170

; ======================================================================
; CODIGO 0x4177..0x42a2  (299 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL COMBATE =====
; ----------------------------------------------------------------------
combate:
	call dibujos_de_los_robots		;4177   ; los dibujos de los robots
	ld hl,0c128h		;417a   ; lo que falta para mover a los que saltan
	ld (hl),003h		;417d   ; a cuanto va cada cosa
	ld hl,0c129h		;417f   ; lo que falta para mover a los que andan
	ld (hl),002h		;4182   ; lo que falta para mover a los que andan
	ld hl,0c12ah		;4184   ; lo que falta para dibujarlos
	ld (hl),001h		;4187   ; lo que falta para dibujarlos
	ld hl,0c12bh		;4189   ; lo que falta para mover los disparos
	ld (hl),003h		;418c   ; lo que falta para mover los disparos
	ld a,000h		;418e   ; a cero
	ld (0c5c5h),a		;4190   ; lo que le queda al efecto
	call sin_disparos		;4193   ; ningun disparo
	call pon_a_los_dos		;4196   ; los dos, en su sitio
	call empieza_el_azar		;4199   ; el azar
	ld a,000h		;419c
	ld c,000h		;419e
	call quita_energia		;41a0   ; la energia del azul
	ld a,001h		;41a3
	ld c,000h		;41a5
	call quita_energia		;41a7   ; la del rojo
vuelta_del_combate:
	ld hl,0c128h		;41aa   ; lo que falta para mover a los que saltan
	dec (hl)			;41ad   ; lo que falta para mover a los que saltan
	jr nz,haz_tiempo		;41ae
	ld (hl),003h		;41b0   ; una de cada tres
	call mueve_a_los_que_saltan		;41b2   ; los que saltan o caen
	jp mueve_a_los_dos		;41b5
haz_tiempo:
	ld hl,00018h		;41b8   ; para que dure lo mismo
	call espera		;41bb   ; hl, cuanto
mueve_a_los_dos:
	ld hl,0c129h		;41be   ; lo que falta para mover a los que andan
	dec (hl)			;41c1   ; lo que falta para mover a los que andan
	jp nz,haz_tiempo_2		;41c2
	ld (hl),006h		;41c5   ; una de cada seis
	ld a,000h		;41c7
	call mueve_un_robot		;41c9   ; el azul
	ld a,001h		;41cc
	call mueve_un_robot		;41ce   ; y el rojo
	call mira_las_patadas		;41d1   ; si se dan una patada
	ld ix,0c585h		;41d4   ; el azul: la columna
	bit 2,(ix+007h)		;41d8   ; el azul ha caido
	jr z,mira_el_rojo		;41dc
	dec (ix+00eh)		;41de   ; lo que falta para acabar
	jr nz,mira_el_rojo		;41e1
estalla_el_azul:
	push ix		;41e3
	call silencio		;41e5   ; la musica, fuera
	ld a,000h		;41e8
	call estalla		;41ea   ; estalla
	pop ix		;41ed
	res 2,(ix+007h)		;41ef   ; ya esta
	bit 2,(ix+027h)		;41f3   ; el rojo: como esta: 80h, lo lleva el ordenador; 8, agachado; 4, ha caido
	ret z			;41f7   ; el rojo sigue en pie
	ld (ix+02eh),000h		;41f8   ; el rojo: lo que falta para acabar
	jp estalla_el_rojo		;41fc   ; o tambien ha caido
mira_el_rojo:
	bit 2,(ix+027h)		;41ff   ; el rojo: como esta: 80h, lo lleva el ordenador; 8, agachado; 4, ha caido
	jr z,siguen_los_dos		;4203
	dec (ix+02eh)		;4205   ; el rojo: lo que falta para acabar
	jr nz,siguen_los_dos		;4208
estalla_el_rojo:
	push ix		;420a
	call silencio		;420c   ; la musica, fuera
	ld a,001h		;420f
	call estalla		;4211   ; estalla
	pop ix		;4214
	res 2,(ix+027h)		;4216   ; ya esta
	bit 2,(ix+007h)		;421a   ; como esta: 80h, lo lleva el ordenador; 8, agachado; 4, ha caido
	ret z			;421e   ; el azul sigue en pie
	ld (ix+00eh),000h		;421f   ; lo que falta para acabar
	jp estalla_el_azul		;4223
siguen_los_dos:
	jp dibuja_a_los_dos		;4226
haz_tiempo_2:
	ld hl,000a0h		;4229   ; para que dure lo mismo
	call espera		;422c   ; hl, cuanto
dibuja_a_los_dos:
	ld hl,0c12ah		;422f   ; lo que falta para dibujarlos
	dec (hl)			;4232   ; lo que falta para dibujarlos
	jr nz,haz_tiempo_3		;4233
	ld (hl),006h		;4235   ; una de cada seis
	ld hl,0c13ch		;4237   ; los sprites, conforme se preparan
	ld (0c2a4h),hl		;423a   ; donde va el sprite siguiente
	ld a,000h		;423d   ; a cero
	ld (0c2a8h),a		;423f   ; cuantos destellos van en este cuadro
	call mira_las_patadas		;4242
	call dibuja_los_robots		;4245   ; sus sprites
	ld a,000h		;4248
	call mira_si_dispara		;424a   ; si dispara el azul
	ld a,001h		;424d
	call mira_si_dispara		;424f   ; si dispara el rojo
	call acaba_el_efecto		;4252   ; el efecto, un poco menos
	jp mueve_los_disparos		;4255
haz_tiempo_3:
	ld hl,00080h		;4258   ; para que dure lo mismo
	call espera		;425b   ; hl, cuanto
	call mira_lo_que_tocan		;425e   ; lo que pisan
	call mira_la_pausa		;4261   ; la pausa
mueve_los_disparos:
	ld hl,0c12bh		;4264   ; lo que falta para mover los disparos
	dec (hl)			;4267   ; lo que falta para mover los disparos
	jr nz,mira_los_golpes		;4268
	ld (hl),001h		;426a   ; lo que falta para mover los disparos
	call mueve_los_dos_disparos		;426c   ; dos pasos
	call mueve_los_dos_disparos		;426f   ; el segundo
mira_los_golpes:
	call mira_los_disparos		;4272   ; si dan a alguien
	ld a,(0c114h)		;4275   ; si es la demostracion
	and a			;4278   ; es una partida
	jp z,vuelta_del_combate		;4279   ; es una partida
	ld a,004h		;427c   ; los cinco botones
mira_los_botones:
	push af			;427e
	call boton		;427f   ; con cualquiera se corta
	jr nz,corta_la_demostracion		;4282
	pop af			;4284
	sub 001h		;4285
	jr nc,mira_los_botones		;4287
	jp vuelta_del_combate		;4289
corta_la_demostracion:
	pop af			;428c
	ret			;428d
registros_del_video_2:
	ld hl,042a2h		;428e
	ld c,000h		;4291
un_registro:
	push bc			;4293
	ld b,(hl)			;4294
	inc hl			;4295
	call registro_del_video		;4296
	pop bc			;4299
	inc c			;429a
	ld a,c			;429b
	cp 008h		;429c   ; los ocho
	jp nz,un_registro		;429e
	ret			;42a1

; ----------------------------------------------------------------------
; DATOS registros_del_video: De R0 a R7
;   0x42a2..0x42aa  (8 bytes)
DATA_registros_del_video:
	defb 002h,0a2h,006h,0ffh,003h,03fh,007h,00ch	; 42a2  .....?..

; ======================================================================
; CODIGO 0x42aa..0x47d5  (1323 bytes)
; ======================================================================


haz_las_ordenes:		; ix, una lista: que, a donde, cuanto y de donde
	ld a,(ix+000h)		;42aa   ; la orden, o su dato
	inc ix		;42ad
	cp 008h		;42af
	ret nc			;42b1   ; 0FFh: se acabo
	and a			;42b2
	ret z			;42b3   ; cero: nada
	ld l,(ix+000h)		;42b4   ; la orden, o su dato
	inc ix		;42b7
	ld h,(ix+000h)		;42b9   ; la orden, o su dato
	inc ix		;42bc
	ld b,a			;42be
	and 003h		;42bf   ; las dos cifras de abajo
	cp 003h		;42c1   ; un solo byte
	jr nz,mira_que_es		;42c3
	ld a,(ix+000h)		;42c5   ; la orden, o su dato
	inc ix		;42c8
	bit 2,b		;42ca   ; a la RAM o al video
	jr z,un_byte_al_video		;42cc
	ld (hl),a			;42ce
	jp haz_las_ordenes		;42cf   ; ix, una lista: que, a donde, cuanto y de donde
un_byte_al_video:
	call escribe_el_video		;42d2
	jp haz_las_ordenes		;42d5   ; ix, una lista: que, a donde, cuanto y de donde
mira_que_es:
	ld a,b			;42d8
	cp 005h		;42d9   ; 5 y 6, un cuadro de caracteres
	jr c,trozo_entero		;42db
	ld d,a			;42dd
	ld c,(ix+000h)		;42de   ; la orden, o su dato
	inc ix		;42e1
	ld b,(ix+000h)		;42e3   ; la orden, o su dato
	inc ix		;42e6
	ld a,020h		;42e8   ; lo que falta hasta la fila siguiente
	sub b			;42ea
	ld e,a			;42eb
	ld a,(ix+000h)		;42ec   ; la orden, o su dato
	inc ix		;42ef
	bit 0,d		;42f1   ; iguales o seguidos
	jr z,caracteres_seguidos		;42f3
	call cuadro_igual		;42f5
	jp haz_las_ordenes		;42f8   ; ix, una lista: que, a donde, cuanto y de donde
caracteres_seguidos:
	call cuadro_seguido		;42fb
	jp haz_las_ordenes		;42fe   ; ix, una lista: que, a donde, cuanto y de donde
trozo_entero:
	ld e,(ix+000h)		;4301   ; la orden, o su dato
	inc ix		;4304
	ld d,(ix+000h)		;4306   ; la orden, o su dato
	inc ix		;4309
	dec a			;430b   ; 1, rellenar el video
	jr z,rellena_el_video		;430c
	dec a			;430e   ; 2, copiarlo al video
	jr z,copia_al_video		;430f
	ld c,(ix+000h)		;4311   ; la orden, o su dato
	inc ix		;4314
	ld b,(ix+000h)		;4316   ; la orden, o su dato
	inc ix		;4319
	ldir		;431b   ; 4, copiarlo en la RAM
	jp haz_las_ordenes		;431d   ; ix, una lista: que, a donde, cuanto y de donde
rellena_el_video:
	push de			;4320
	pop bc			;4321
	ld a,(ix+000h)		;4322   ; la orden, o su dato
	inc ix		;4325
	call rellena_el_video_2		;4327   ; a, con que
	jp haz_las_ordenes		;432a   ; ix, una lista: que, a donde, cuanto y de donde
copia_al_video:
	ld c,(ix+000h)		;432d   ; la orden, o su dato
	inc ix		;4330
	ld b,(ix+000h)		;4332   ; la orden, o su dato
	inc ix		;4335
	call de_la_RAM_al_video		;4337
	jp haz_las_ordenes		;433a   ; ix, una lista: que, a donde, cuanto y de donde
cuadro_igual:
	ld d,b			;433d
una_casilla_igual:
	ld (hl),a			;433e
	inc hl			;433f
	dec d			;4340
	jp nz,una_casilla_igual		;4341
	add hl,de			;4344   ; la fila de abajo
	dec c			;4345
	jp nz,cuadro_igual		;4346
	ret			;4349
cuadro_seguido:
	ld d,b			;434a
una_casilla_seguida:
	ld (hl),a			;434b
	inc a			;434c   ; el caracter siguiente
	inc hl			;434d
	dec d			;434e
	jp nz,una_casilla_seguida		;434f
	add hl,de			;4352   ; la fila de abajo
	dec c			;4353
	jp nz,cuadro_seguido		;4354
	ret			;4357

; ----------------------------------------------------------------------
; ===== CUENTAS Y ESPERAS =====
; ----------------------------------------------------------------------
multiplica:		; nadie la llama
	push bc			;4358
	push de			;4359
	ld hl,00000h		;435a
un_bit:
	srl b		;435d   ; entre 2
	rr c		;435f
	jr nc,el_bit_siguiente		;4361
	add hl,de			;4363   ; si toca, se suma
el_bit_siguiente:
	sla e		;4364   ; DE por 2
	rl d		;4366
	ld a,b			;4368
	or c			;4369   ; quedan mas
	jp nz,un_bit		;436a
	pop de			;436d
	pop bc			;436e
	ret			;436f
divide:		; b y c entre de
	push hl			;4370
	ld h,000h		;4371
	ld l,b			;4373
	ld a,003h		;4374   ; dos bits de una vez
	ld b,000h		;4376
un_bit_del_cociente:
	sla c		;4378   ; por 2
	rl l		;437a
	rl h		;437c
	sbc hl,de		;437e   ; cabe
	jr nc,apunta_el_bit		;4380
	add hl,de			;4382
	res 0,a		;4383   ; no cabia
apunta_el_bit:
	scf			;4385
	rl a		;4386
	rl b		;4388
	jp nc,un_bit_del_cociente		;438a
	sla c		;438d   ; por 2
	rl l		;438f
	rl h		;4391
	sbc hl,de		;4393   ; cabe
	jr nc,cociente		;4395
	add hl,de			;4397
	res 0,a		;4398   ; no cabia
cociente:
	pop hl			;439a
	ret			;439b
sitio_de_un_punto:		; nadie la llama
	push bc			;439c
	push de			;439d
	ld a,l			;439e
	add a,010h		;439f   ; su margen
	ld l,a			;43a1
	ld a,h			;43a2
	and 007h		;43a3   ; el punto
	ld b,a			;43a5
	ld a,l			;43a6
	and 0f8h		;43a7   ; la fila
	rrca			;43a9   ; por treinta y dos
	rrca			;43aa
	rrca			;43ab
	ld d,a			;43ac
	ld e,000h		;43ad
	ld a,l			;43af
	and 007h		;43b0   ; la linea
	ld l,a			;43b2
	ld a,h			;43b3
	and 0f8h		;43b4   ; la columna
	add a,l			;43b6
	ld l,a			;43b7
	ld h,000h		;43b8
	add hl,de			;43ba
	inc b			;43bb
	ld a,000h		;43bc
	scf			;43be   ; un solo punto
corre_el_punto:
	rr a		;43bf
	djnz corre_el_punto		;43c1
	pop de			;43c3
	pop bc			;43c4
	ret			;43c5
espera:		; hl, cuanto
	push af			;43c6
una_vuelta_de_espera:
	dec hl			;43c7
	ld a,l			;43c8
	or h			;43c9   ; aun queda
	jr nz,una_vuelta_de_espera		;43ca
	pop af			;43cc
	ret			;43cd
espera_larga:		; a, cuantas
	ld hl,08000h		;43ce   ; un cuarto de segundo
	call espera		;43d1   ; hl, cuanto
	dec a			;43d4
	jr nz,espera_larga		;43d5   ; a, cuantas
	ret			;43d7
empieza_el_azar:
	push af			;43d8
	push hl			;43d9
	ld hl,0c116h		;43da   ; por donde va el numero al azar
	ld a,r		;43dd   ; del contador de refresco
	ld (hl),a			;43df   ; por donde va el numero al azar
	inc hl			;43e0
	ld (hl),040h		;43e1   ; en el primer cuarto del cartucho
	pop hl			;43e3
	pop af			;43e4
	ret			;43e5
al_azar_hasta:		; c, hasta cuanto; nadie la llama
	push bc			;43e6
	push hl			;43e7
	call al_azar		;43e8   ; sale en a
	ld l,a			;43eb
	ld a,000h		;43ec
	ld b,008h		;43ee   ; ocho bits
reparte:
	sla l		;43f0   ; HL por 2
	rl a		;43f2
	cp c			;43f4
	jr c,siguiente_vuelta		;43f5
	sub c			;43f7   ; lo que sobra
siguiente_vuelta:
	dec b			;43f8
	jr nz,reparte		;43f9
	pop hl			;43fb
	pop bc			;43fc
	ret			;43fd
al_azar:		; sale en a
	push de			;43fe
	push hl			;43ff
	ld hl,(0c116h)		;4400   ; por donde va el numero al azar
	ld a,r		;4403   ; del contador de refresco
	and 00fh		;4405   ; salta un poco
	ld e,a			;4407
	ld d,000h		;4408
	add hl,de			;440a
	ld a,h			;440b
	and 03fh		;440c   ; siempre dentro del cartucho
	or 040h		;440e   ; desde 4000h
	ld h,a			;4410
	ld a,(hl)			;4411   ; el byte que haya ahi
	ld (0c116h),hl		;4412   ; por donde va el numero al azar
	pop hl			;4415
	pop de			;4416
	ret			;4417
mira_la_pausa:
	call tecla_STOP		;4418
	ret nz			;441b   ; STOP no esta apretada
	push de			;441c
	push hl			;441d
	ld a,0ffh		;441e   ; la musica, callada
	ld (0c2cah),a		;4420   ; si la musica no debe sonar
	ld a,008h		;4423   ; guarda los tres volumenes
	call lee_un_registro_del_sonido		;4425
	ld h,a			;4428
	ld a,009h		;4429
	call lee_un_registro_del_sonido		;442b
	ld l,a			;442e
	ld a,00ah		;442f   ; el ultimo
	call lee_un_registro_del_sonido		;4431
	ld d,a			;4434
	ld e,000h		;4435   ; y los baja a cero
	ld a,008h		;4437
	call escribe_un_registro_del_sonido		;4439   ; a, cual; e, que
	ld a,009h		;443c
	call escribe_un_registro_del_sonido		;443e   ; a, cual; e, que
	ld a,00ah		;4441
	call escribe_un_registro_del_sonido		;4443   ; a, cual; e, que
hasta_que_la_suelte:
	call tecla_STOP		;4446
	jr z,hasta_que_la_suelte		;4449
en_pausa:
	call cambia_quien_juega		;444b   ; quien juega
	jr z,sin_pausa		;444e
	call tecla_STOP		;4450
	jr nz,en_pausa		;4453
hasta_que_la_suelte_2:
	call tecla_STOP		;4455
	jr z,hasta_que_la_suelte_2		;4458
	ld a,008h		;445a
	ld e,h			;445c   ; los volumenes, como estaban
	call escribe_un_registro_del_sonido		;445d   ; a, cual; e, que
	inc a			;4460
	ld e,l			;4461
	call escribe_un_registro_del_sonido		;4462   ; a, cual; e, que
	inc a			;4465
	ld e,d			;4466
	call escribe_un_registro_del_sonido		;4467   ; a, cual; e, que
	inc a			;446a
	xor a			;446b
	ld (0c2cah),a		;446c   ; si la musica no debe sonar
sin_pausa:
	pop hl			;446f
	pop de			;4470
	ret			;4471
tecla_STOP:
	ld a,007h		;4472
	call fila_del_teclado		;4474   ; a, cual
	and 010h		;4477
	ret			;4479
cambia_quien_juega:		; SELECT con 0, 1 o 2, en la pausa
	push af			;447a
	push ix		;447b
	ld ix,0c585h		;447d   ; el azul: la columna
	ld a,007h		;4481
	call fila_del_teclado		;4483   ; a, cual
	and 040h		;4486   ; SELECT
	jp nz,ya_esta		;4488
	ld a,000h		;448b
	call fila_del_teclado		;448d   ; a, cual
	and 007h		;4490   ; el 0, el 1 y el 2
	cp 007h		;4492   ; ninguna
	jp z,ya_esta		;4494
	cp 006h		;4497   ; el 0: nadie
	jp nz,mira_el_1		;4499
	set 7,(ix+007h)		;449c   ; como esta: 80h, lo lleva el ordenador; 8, agachado; 4, ha caido
	set 7,(ix+027h)		;44a0   ; los dos, del ordenador
	jp ya_esta		;44a4
mira_el_1:
	cp 005h		;44a7   ; el 1: una persona
	jp nz,mira_el_2		;44a9
	res 7,(ix+007h)		;44ac   ; como esta: 80h, lo lleva el ordenador; 8, agachado; 4, ha caido
	set 7,(ix+027h)		;44b0   ; el rojo: como esta: 80h, lo lleva el ordenador; 8, agachado; 4, ha caido
	jp ya_esta		;44b4
mira_el_2:
	cp 003h		;44b7   ; el 2: las dos
	jp nz,ya_esta		;44b9
	res 7,(ix+007h)		;44bc   ; como esta: 80h, lo lleva el ordenador; 8, agachado; 4, ha caido
	res 7,(ix+027h)		;44c0   ; el rojo: como esta: 80h, lo lleva el ordenador; 8, agachado; 4, ha caido
ya_esta:
	pop ix		;44c4
	pop af			;44c6
	ret			;44c7

; ----------------------------------------------------------------------
; ===== ENTRE ESCENA Y ESCENA =====
; ----------------------------------------------------------------------
energia_a_puntos:		; sale en a quien ha ganado
	push bc			;44c8
	push hl			;44c9
	push ix		;44ca
	ld b,000h		;44cc
	ld hl,04870h		;44ce   ; el letrero del azul
	ld ix,0c585h		;44d1   ; el azul: la columna
	ld a,(ix+00eh)		;44d5   ; lo que falta para acabar
	and a			;44d8
	jr nz,cuenta_la_energia		;44d9
	ld b,001h		;44db
	ld hl,048a3h		;44dd   ; el del rojo
	ld ix,0c5a5h		;44e0   ; el rojo: la columna
	ld a,(ix+00eh)		;44e4   ; lo que falta para acabar
	dec a			;44e7
	cp 0ffh		;44e8   ; han caido los dos
	jr z,apunta_quien_gana		;44ea
cuenta_la_energia:
	bit 7,(ix+007h)		;44ec   ; como esta: 80h, lo lleva el ordenador; 8, agachado; 4, ha caido
	jr nz,apunta_quien_gana		;44f0   ; el ordenador no suma
	ld d,(ix+006h)		;44f2   ; su energia
	push de			;44f5
	call escribe_un_letrero		;44f6   ; hl, donde y que
	ld a,(0c10fh)		;44f9   ; la escena; con el bit 7, una de las secretas
	ld de,00005h		;44fc   ; cincuenta puntos por cada una
	bit 7,a		;44ff
	jr z,prepara_la_cuenta		;4501
	ld de,0000ah		;4503   ; en las secretas, cien
prepara_la_cuenta:
	ld (0c10ch),de		;4506   ; cuanto vale cada punto de energia al ganar
	ld de,00000h		;450a
	ld a,b			;450d
una_menos:
	push af			;450e
	ld a,(ix+006h)		;450f   ; su energia
	and a			;4512
	jr z,acaba_la_cuenta		;4513
	ld hl,068b8h		;4515   ; el sonido
	call efecto		;4518   ; hl, cual
	pop af			;451b
	push af			;451c
	ld c,001h		;451d
	call quita_energia		;451f   ; a, a quien; c, cuanto
	ld bc,(0c10ch)		;4522   ; cuanto vale cada punto de energia al ganar
	call suma_puntos		;4526   ; a sus puntos
	ld hl,(0c10ch)		;4529   ; cuanto vale cada punto de energia al ganar
	add hl,de			;452c
	push hl			;452d
	ld de,003e8h		;452e   ; con tres o cuatro cifras
	sbc hl,de		;4531
	jr nc,con_cuatro_cifras		;4533
	add hl,de			;4535
	ld de,018d1h		;4536
	call tres_cifras		;4539
	jr espera_un_poco		;453c
con_cuatro_cifras:
	add hl,de			;453e
	ld de,018d0h		;453f
	call cuatro_cifras		;4542
espera_un_poco:
	pop hl			;4545
	ex de,hl			;4546
	ld hl,01000h		;4547   ; una espera
	call espera		;454a   ; hl, cuanto
	pop af			;454d
	jr una_menos		;454e
acaba_la_cuenta:
	pop af			;4550
	pop de			;4551
	ld (ix+006h),d		;4552   ; su energia
apunta_quien_gana:
	ld (0c113h),a		;4555   ; quien ha ganado: 0, el azul; 1, el rojo; FFh, nadie
	pop ix		;4558
	pop hl			;455a
	pop bc			;455b
	ret			;455c
mueve_el_marcador:		; a, quien ha ganado
	push bc			;455d
	push de			;455e
	push hl			;455f
	cp 002h		;4560   ; un regalo para el azul
	jr z,hacia_el_azul		;4562
	cp 0ffh		;4564   ; nadie
	jr nz,hacia_que_lado		;4566
	ld a,(0c100h)		;4568   ; cuantas personas juegan: 0, ninguna; 1 o 2
	dec a			;456b
	jr nz,marcador_listo		;456c   ; con dos, no se mueve
	inc a			;456e
hacia_que_lado:
	ld de,04241h		;456f   ; de azul a rojo
	ld b,000h		;4572
	ld c,0ffh		;4574   ; uno menos
	and a			;4576
	jr nz,cual_cambia		;4577
	ld a,(0c100h)		;4579   ; cuantas personas juegan: 0, ninguna; 1 o 2
	dec a			;457c
	jr z,marcador_listo		;457d
hacia_el_azul:
	ld de,04142h		;457f   ; de rojo a azul
	ld b,0ffh		;4582
	ld c,001h		;4584   ; uno mas
cual_cambia:
	ld a,(0c111h)		;4586   ; el marcador: 0, gana el rojo; 6, gana el azul
	add a,c			;4589
	cp 007h		;458a   ; ya estaba en la punta
	jr nc,marcador_listo		;458c
	ld (0c111h),a		;458e   ; el marcador: 0, gana el rojo; 6, gana el azul
	add a,b			;4591
	ld c,a			;4592
	ld b,000h		;4593
	ld hl,0184dh		;4595
	add hl,bc			;4598
	ld b,004h		;4599   ; cuatro parpadeos
un_parpadeo:
	push bc			;459b
	push hl			;459c
	ld hl,068a6h		;459d   ; el sonido
	call efecto		;45a0   ; hl, cual
	pop hl			;45a3
	push hl			;45a4
	ld a,d			;45a5
	call escribe_el_video		;45a6
	ld hl,04000h		;45a9   ; de un color
	call espera		;45ac   ; hl, cuanto
	pop hl			;45af
	push hl			;45b0
	ld a,e			;45b1
	call escribe_el_video		;45b2
	ld hl,04000h		;45b5   ; y del otro
	call espera		;45b8   ; hl, cuanto
	pop hl			;45bb
	pop bc			;45bc
	djnz un_parpadeo		;45bd
	ld a,d			;45bf
	call escribe_el_video		;45c0
	ld hl,0184dh		;45c3
	ld de,0e925h		;45c6   ; el marcador, en la copia
	ld bc,00006h		;45c9   ; y a la copia
	call del_video_a_la_RAM		;45cc
marcador_listo:
	pop hl			;45cf
	pop de			;45d0
	pop bc			;45d1
	ret			;45d2
pantalla_del_final:
	ld c,007h		;45d3
	ld b,001h		;45d5   ; fondo negro
	call registro_del_video		;45d7
	ld hl,00000h		;45da
	ld de,0c5d8h		;45dd   ; los dibujos de los caracteres
	ld bc,00800h		;45e0   ; las letras, a los otros dos tercios
	call del_video_a_la_RAM		;45e3
	ld hl,02000h		;45e6
	ld de,0cdd8h		;45e9   ; los colores de los caracteres
	ld bc,00800h		;45ec
	call del_video_a_la_RAM		;45ef
	ld hl,0c5d8h		;45f2   ; los dibujos de los caracteres
	ld de,00800h		;45f5
	ld bc,00800h		;45f8
	call de_la_RAM_al_video		;45fb
	ld hl,0c5d8h		;45fe   ; los dibujos de los caracteres
	ld de,01000h		;4601
	ld bc,00800h		;4604
	call de_la_RAM_al_video		;4607
	ld hl,0cdd8h		;460a   ; los colores de los caracteres
	ld de,02800h		;460d
	ld bc,00800h		;4610
	call de_la_RAM_al_video		;4613
	ld hl,0cdd8h		;4616   ; los colores de los caracteres
	ld de,03000h		;4619
	ld bc,00800h		;461c
	call de_la_RAM_al_video		;461f
	ld hl,0e958h		;4622   ; el campo, casilla a casilla
	ld de,0e959h		;4625   ; el campo, casilla a casilla
	ld bc,0027fh		;4628   ; el campo, vacio
	ld (hl),000h		;462b   ; el campo, casilla a casilla
	ldir		;462d   ; 639 bytes
	ld hl,048d6h		;462f   ; HIGH-SCORE
	call escribe_un_letrero		;4632   ; hl, donde y que
	ld hl,0634ah		;4635   ; la musica
	call empieza_la_musica		;4638   ; hl, cual
	ld a,(0c100h)		;463b   ; cuantas personas juegan: 0, ninguna; 1 o 2
	dec a			;463e
	jp z,final_de_uno		;463f   ; con uno solo
	ld a,(0c111h)		;4642   ; el marcador: 0, gana el rojo; 6, gana el azul
	and a			;4645   ; ha ganado el rojo
	jr z,gana_el_rojo		;4646   ; gana el rojo
	ld de,0ea7ch		;4648   ; el campo, casilla a casilla
	ld hl,04934h		;464b   ; un marco
	ld a,000h		;464e
	call escribe_ahi		;4650   ; de, donde
	ld de,0ea9dh		;4653   ; el campo, casilla a casilla
	ld hl,04953h		;4656   ; WINNER
	xor a			;4659
	call escribe_ahi		;465a   ; de, donde
	ld de,0eb8ah		;465d   ; el campo, casilla a casilla
	ld hl,04934h		;4660
	ld a,008h		;4663
	call escribe_ahi		;4665   ; de, donde
	ld de,0ebabh		;4668   ; el campo, casilla a casilla
	ld hl,0495eh		;466b   ; LOSER
	xor a			;466e
	call escribe_ahi		;466f   ; de, donde
	ld ix,0c585h		;4672   ; el azul: la columna
	ld (ix+000h),04ch		;4676   ; el azul, arriba
	ld (ix+001h),03eh		;467a   ; su linea
	ld (ix+020h),0b4h		;467e   ; el rojo, abajo
	ld (ix+021h),07eh		;4682   ; el rojo: su linea
	set 2,(ix+027h)		;4686   ; y tumbado
	ld a,001h		;468a
	jr dibuja_el_final		;468c
gana_el_rojo:
	ld de,0eb7ch		;468e   ; el campo, casilla a casilla
	ld hl,04934h		;4691   ; un marco
	ld a,000h		;4694
	call escribe_ahi		;4696   ; de, donde
	ld de,0eb9dh		;4699   ; el campo, casilla a casilla
	ld hl,0495eh		;469c   ; LOSER
	xor a			;469f
	call escribe_ahi		;46a0   ; de, donde
	ld de,0ea8ah		;46a3   ; el campo, casilla a casilla
	ld hl,04934h		;46a6
	ld a,008h		;46a9
	call escribe_ahi		;46ab   ; de, donde
	ld de,0eaabh		;46ae   ; el campo, casilla a casilla
	ld hl,04953h		;46b1   ; WINNER
	xor a			;46b4
	call escribe_ahi		;46b5   ; de, donde
	ld ix,0c585h		;46b8   ; el azul: la columna
	ld (ix+000h),04ch		;46bc   ; su columna
	ld (ix+001h),07eh		;46c0   ; su linea
	set 2,(ix+007h)		;46c4   ; el azul, tumbado
	ld (ix+020h),0b4h		;46c8   ; el rojo: su columna
	ld (ix+021h),03eh		;46cc   ; el rojo: su linea
	ld a,000h		;46d0
dibuja_el_final:
	jp pinta_el_final		;46d2
final_de_uno:
	ld hl,048f1h		;46d5   ; YOUR-SCORE
	call escribe_un_letrero		;46d8   ; hl, donde y que
	ld de,01a4ch		;46db
	ld hl,(0c101h)		;46de   ; los puntos del azul, de diez en diez
	ld a,(0c103h)		;46e1   ; los puntos del azul, lo que pasa de 50000
	call escribe_los_puntos		;46e4   ; hl y a, cuantos; de, donde
	ld ix,0c585h		;46e7   ; el azul: la columna
	ld (ix+000h),080h		;46eb   ; el azul, encima del letrero
	ld (ix+001h),056h		;46ef   ; su linea
	set 2,(ix+007h)		;46f3   ; tumbado
	ld (ix+020h),0d0h		;46f7   ; y el rojo, al lado
	ld (ix+021h),076h		;46fb   ; el rojo: su linea
	ld a,000h		;46ff
pinta_el_final:
	push af			;4701
	call dibuja_los_robots		;4702   ; los dos
	ld de,0186ch		;4705
	ld hl,(0c107h)		;4708   ; el record
	ld a,(0c109h)		;470b   ; el record, lo que pasa de 50000
	call escribe_los_puntos		;470e   ; el record
	ld de,(0c101h)		;4711   ; los puntos del azul, de diez en diez
	ld a,(0c103h)		;4715   ; los puntos del azul, lo que pasa de 50000
	ld b,a			;4718
	ld hl,(0c104h)		;4719   ; los puntos del rojo, de diez en diez
	ld a,(0c106h)		;471c   ; los puntos del rojo, lo que pasa de 50000
	call compara_los_puntos		;471f   ; cual de los dos tiene mas
	inc c			;4722
	dec c			;4723
	jr nz,compara_con_el_record		;4724
	ex de,hl			;4726
	ld b,a			;4727
compara_con_el_record:
	ld hl,(0c107h)		;4728   ; el record
	ld a,(0c109h)		;472b   ; el record, lo que pasa de 50000
	call compara_los_puntos		;472e   ; sale en c quien tiene mas
	inc c			;4731
	dec c			;4732
	jp z,espera_el_boton		;4733   ; no lo mejora
	ld (0c107h),de		;4736   ; el record
	ld a,b			;473a
	ld (0c109h),a		;473b   ; el record, lo que pasa de 50000
espera_el_boton:
	call algun_boton		;473e   ; cualquier boton
	jr nz,estalla_y_acaba		;4741
	ld a,(0c5c7h)		;4743   ; las vueltas que ha dado la musica
	cp 002h		;4746   ; o dos vueltas de la musica
	jr nc,estalla_y_acaba		;4748
	jp espera_el_boton		;474a
estalla_y_acaba:
	call silencio		;474d   ; silencio
	pop af			;4750
	call estalla		;4751   ; estalla el que ha perdido
	ld a,002h		;4754   ; un momento
	call espera_larga		;4756   ; a, cuantas
	ret			;4759
escribe_los_puntos:		; hl y a, cuantos; de, donde
	push de			;475a
	push hl			;475b
	push af			;475c
	srl a		;475d   ; entre 2
	cp 00ah		;475f   ; mas de un millon
	jr c,cifra_de_las_centenas		;4761
	pop af			;4763
	pop hl			;4764
	or 001h		;4765
	ld hl,0c34fh		;4767   ; se queda en 999990
	push hl			;476a
	push af			;476b
	ld a,009h		;476c   ; todo nueves
cifra_de_las_centenas:
	ld l,a			;476e
	ld h,000h		;476f
	and a			;4771
	call nz,una_cifra		;4772
	pop af			;4775
	pop hl			;4776
	pop de			;4777
	inc de			;4778
	and 001h		;4779   ; lo que pasa de 50000
	ld b,a			;477b
	add a,a			;477c   ; por 4
	add a,a			;477d
	add a,b			;477e   ; por cinco
	call cinco_cifras		;477f   ; hl, el numero; de, donde
	ret			;4782
compara_los_puntos:		; sale en c quien tiene mas
	push af			;4783
	push hl			;4784
	cp b			;4785   ; lo que pasa de 50000
	ld c,001h		;4786
	jr c,comparados		;4788
	ld c,000h		;478a   ; el segundo
	jr nz,comparados		;478c
	xor a			;478e
	sbc hl,de		;478f   ; empatan en lo alto
	adc a,000h		;4791
	ld c,a			;4793
comparados:
	pop hl			;4794
	pop af			;4795
	ret			;4796
lo_listo_que_es_2:
	push bc			;4797
	push hl			;4798
	ld a,(0c100h)		;4799   ; cuantas personas juegan: 0, ninguna; 1 o 2
	cp 002h		;479c   ; con dos no hay ordenador
	jr z,no_cambia_nada		;479e
	ld a,(0c10fh)		;47a0   ; la escena; con el bit 7, una de las secretas
	ld hl,047d5h		;47a3
	cp 010h		;47a6   ; las dieciseis primeras
	jr c,apuntalo		;47a8
	ld hl,047e5h		;47aa   ; las demas
apuntalo:
	and 00fh		;47ad
	ld c,a			;47af
	ld b,000h		;47b0
	add hl,bc			;47b2
	ld a,(hl)			;47b3
	ld (0c112h),a		;47b4   ; lo listo que es el ordenador, de 0 a 3
	ld a,(0c100h)		;47b7   ; cuantas personas juegan: 0, ninguna; 1 o 2
	dec a			;47ba
	jr nz,no_cambia_nada		;47bb
	ld b,00ah		;47bd   ; cada rayo suyo quita 10
	ld a,(0c10fh)		;47bf   ; la escena; con el bit 7, una de las secretas
	cp 020h		;47c2   ; desde la 33
	jr c,apunta_el_dano		;47c4
	ld b,00fh		;47c6   ; quita 15
	cp 030h		;47c8   ; desde la 49
	jr c,apunta_el_dano		;47ca
	ld b,014h		;47cc   ; quita 20
apunta_el_dano:
	ld a,b			;47ce
	ld (0c599h),a		;47cf   ; el dano que recibe el azul
no_cambia_nada:
	pop hl			;47d2
	pop bc			;47d3
	ret			;47d4

; ----------------------------------------------------------------------
; DATOS lo_listo_que_es_en_cada_escena: De 0 a 3, treinta y dos escenas
;   0x47d5..0x47f5  (32 bytes)
DATA_lo_listo_que_es_en_cada_escena:
	defb 000h,000h,001h,002h,002h,002h,001h,002h,002h,002h,002h,001h,002h,002h,001h,002h	; 47d5  ................
	defb 003h,003h,001h,003h,003h,003h,001h,003h,003h,003h,003h,001h,003h,003h,001h,003h	; 47e5  ................

; ======================================================================
; CODIGO 0x47f5..0x4860  (107 bytes)
; ======================================================================


escena_siguiente:
	push bc			;47f5
	push de			;47f6
	push hl			;47f7
	ld a,(0c10fh)		;47f8   ; la escena; con el bit 7, una de las secretas
	ld b,a			;47fb
	and 07fh		;47fc   ; era una secreta: a la que tocaba
	cp b			;47fe
	jr nz,apunta_la_cifra		;47ff
	inc a			;4801   ; la de despues
	cp 040h		;4802   ; son sesenta y cuatro
	jr c,numero_del_letrero		;4804
	ld a,030h		;4806   ; y luego se repiten las dieciseis ultimas
numero_del_letrero:
	push af			;4808
	ld a,(0c110h)		;4809   ; el numero que se ve en el letrero
	inc a			;480c
	cp 064h		;480d   ; del 99 se pasa al 0
	jr c,guarda_el_numero		;480f
	xor a			;4811
guarda_el_numero:
	ld (0c110h),a		;4812   ; el numero que se ve en el letrero
	pop af			;4815
apunta_la_cifra:
	ld (0c10fh),a		;4816   ; la escena; con el bit 7, una de las secretas
	ld a,(0c10fh)		;4819   ; la escena; con el bit 7, una de las secretas
	dec a			;481c   ; la que se acaba de jugar
	and 00fh		;481d   ; cual de las dieciseis
	ld c,a			;481f
	ld b,000h		;4820
	ld de,0c118h		;4822   ; lo apuntado
	ld hl,04860h		;4825   ; contra lo que hace falta
	add hl,bc			;4828   ; el que toca
	ex de,hl			;4829
	add hl,bc			;482a
	push hl			;482b
	ld a,(0c113h)		;482c   ; quien ha ganado: 0, el azul; 1, el rojo; FFh, nadie
	ld hl,0c58bh		;482f   ; la energia del azul
	and a			;4832   ; el azul
	jr z,ultima_cifra		;4833
	ld hl,0c5abh		;4835   ; o la del rojo
ultima_cifra:
	ld a,(hl)			;4838   ; la energia del rojo
quita_diez:
	sub 00ah		;4839
	jr nc,quita_diez		;483b
	add a,00ah		;483d   ; lo que sobra
	pop hl			;483f
	ld (hl),a			;4840
	ld a,(0c10fh)		;4841   ; la escena; con el bit 7, una de las secretas
	and 003h		;4844   ; cada cuatro escenas
	jr nz,cifra_apuntada		;4846
	ld b,004h		;4848   ; las cuatro cifras
mira_una_cifra:
	ld a,(de)			;484a
	cp (hl)			;484b   ; es la que hace falta
	jr nz,cifra_apuntada		;484c
	ld (hl),0ffh		;484e   ; se gasta
	dec hl			;4850
	dec de			;4851
	djnz mira_una_cifra		;4852
	ld a,(0c10fh)		;4854   ; la escena; con el bit 7, una de las secretas
	or 080h		;4857   ; las cuatro: una escena secreta
	ld (0c10fh),a		;4859   ; la escena; con el bit 7, una de las secretas
cifra_apuntada:
	pop hl			;485c
	pop de			;485d
	pop bc			;485e
	ret			;485f

; ----------------------------------------------------------------------
; DATOS cifras_que_abren_las_secretas: 1111, 8888, 6666 y 0000
;   0x4860..0x4870  (16 bytes)
DATA_cifras_que_abren_las_secretas:
	defb 001h,001h,001h,001h,008h,008h,008h,008h,006h,006h,006h,006h,000h,000h,000h,000h	; 4860  ................

; ----------------------------------------------------------------------
; DATOS letreros_del_bonus: El del azul y el del rojo
;   0x4870..0x48d6  (102 bytes)
DATA_letreros_del_bonus:
	defb 081h,0e9h,033h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,034h	; 4870  ..30000000000004
	defb 0feh,012h,031h,040h,002h,00fh,00eh,015h,013h,040h,020h,020h,020h,020h,040h,032h	; 4880  ..1@.....@    @2
	defb 0feh,012h,035h,037h,037h,037h,037h,037h,037h,037h,037h,037h,037h,037h,037h,036h	; 4890  ..57777777777776
	defb 0ffh,0ffh,0ffh,081h,0e9h,03bh,038h,038h,038h,038h,038h,038h,038h,038h,038h,038h	; 48a0  .....;8888888888
	defb 038h,038h,03ch,0feh,012h,039h,040h,002h,00fh,00eh,015h,013h,040h,020h,020h,020h	; 48b0  88<..9@.....@   
	defb 020h,040h,03ah,0feh,012h,03dh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh	; 48c0   @:..=??????????
	defb 03fh,03fh,03eh,0ffh,0ffh,0ffh	; 48d0

; ----------------------------------------------------------------------
; DATOS letreros_del_final: HIGH SCORE y YOUR SCORE
;   0x48d6..0x4934  (94 bytes)
DATA_letreros_del_final:
	defb 023h,0e9h,008h,009h,007h,008h,01fh,013h,003h,00fh,012h,005h,0feh,016h,040h,040h	; 48d6  #.............@@
	defb 040h,040h,040h,040h,040h,020h,040h,040h,0ffh,0ffh,0ffh,0e1h,0eah,033h,030h,030h	; 48e6  @@@@@ @@.....300
	defb 030h,030h,030h,030h,030h,030h,030h,030h,030h,030h,034h,0feh,012h,031h,040h,019h	; 48f6  00000000004..1@.
	defb 00fh,015h,012h,01fh,013h,003h,00fh,012h,005h,040h,032h,0feh,012h,031h,040h,040h	; 4906  .........@2..1@@
	defb 040h,040h,040h,040h,040h,040h,020h,040h,040h,040h,032h,0feh,012h,035h,037h,037h	; 4916  @@@@@@ @@@2..577
	defb 037h,037h,037h,037h,037h,037h,037h,037h,037h,037h,036h,0ffh,0ffh,0ffh	; 4926  77777777776...

; ----------------------------------------------------------------------
; DATOS letreros_de_los_dos: WINNER y LOSER, y restos de codigo
;   0x4934..0x4987  (83 bytes)
DATA_letreros_de_los_dos:
	defb 033h,030h,030h,030h,030h,030h,030h,030h,030h,034h,0feh,016h,031h,0feh,008h,032h	; 4934  3000000004..1..2
	defb 0feh,016h,035h,037h,037h,037h,037h,037h,037h,037h,037h,036h,0ffh,0ffh,0ffh,040h	; 4944  ..5777777776...@
	defb 017h,009h,00eh,00eh,005h,012h,040h,0ffh,0ffh,0ffh,040h,00ch,00fh,013h,005h,012h	; 4954  ......@...@.....
	defb 040h,040h,0ffh,0ffh,0ffh,03ah,033h,0c1h,03ch,032h,033h,0c1h,0feh,010h,020h,001h	; 4964  @@...:3.<23... .
	defb 0afh,032h,033h,0c1h,01eh,0dfh,0feh,008h,038h,002h,01eh,03fh,03eh,00fh,0cdh,0adh	; 4974  .23.....8..?>...
	defb 069h,0f3h,0c9h	; 4984

; ======================================================================
; CODIGO 0x4987..0x49bb  (52 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA INTERRUPCION Y LOS SPRITES =====
; ----------------------------------------------------------------------
pon_la_interrupcion:
	di			;4987
	ld hl,0fd9fh		;4988   ; el gancho
	ld de,0c12ch		;498b   ; guarda lo que hubiera
	ld bc,00003h		;498e
	ldir		;4991   ; 3 bytes
	ld hl,049bbh		;4993   ; un salto a la nuestra
	ld de,0fd9fh		;4996   ; en el gancho
	ld bc,00003h		;4999
	ldir		;499c   ; 3 bytes
	xor a			;499e
	ld (0c115h),a		;499f   ; si se esta usando el video
	ld (0c2cah),a		;49a2   ; si la musica no debe sonar
	ld hl,0c13ch		;49a5   ; los sprites, conforme se preparan
	ld (0c2a6h),hl		;49a8   ; por donde empieza esta vez
	ld (0c2a4h),hl		;49ab   ; donde va el sprite siguiente
	ld a,0ffh		;49ae   ; las tres voces, calladas
	ld (0c5d4h),a		;49b0   ; el volumen de la voz A; con el bit 7, no toca
	ld (0c5d5h),a		;49b3   ; el volumen de la voz B; con el bit 7, no toca
	ld (0c5d6h),a		;49b6   ; el volumen de la voz C; con el bit 7, no toca
	ei			;49b9
	ret			;49ba

; ----------------------------------------------------------------------
; DATOS salto_a_la_interrupcion: JP 49BEh
;   0x49bb..0x49be  (3 bytes)
DATA_salto_a_la_interrupcion:
	defb 0c3h,0beh,049h	; 49bb

; ======================================================================
; CODIGO 0x49be..0x49fe  (64 bytes)
; ======================================================================


interrupcion:
	di			;49be
	push af			;49bf
	push bc			;49c0
	push de			;49c1
	push hl			;49c2
	push ix		;49c3
	push iy		;49c5
	exx			;49c7
	ex af,af'			;49c8   ; lo guarda en los de repuesto
	push af			;49c9
	push bc			;49ca
	push de			;49cb
	push hl			;49cc
	ld a,(0c2cah)		;49cd   ; si la musica no debe sonar
	and a			;49d0   ; puede sonar
	jp nz,sprites_de_la_interrupcion		;49d1   ; la musica esta parada
	dec a			;49d4
	ld (0c2cah),a		;49d5   ; si la musica no debe sonar
	call sigue_la_musica		;49d8   ; la musica
	xor a			;49db
	ld (0c2cah),a		;49dc   ; si la musica no debe sonar
sprites_de_la_interrupcion:
	ld a,(0c115h)		;49df   ; si se esta usando el video
	and a			;49e2   ; nadie lo usa
	jp nz,sal_de_la_interrupcion		;49e3   ; alguien usa el video
	ld a,(0c2cbh)		;49e6   ; si los sprites no deben mandarse
	and a			;49e9   ; se mandan
	call z,manda_los_sprites_2		;49ea   ; manda los sprites
	di			;49ed
sal_de_la_interrupcion:
	pop hl			;49ee
	pop de			;49ef
	pop bc			;49f0
	pop af			;49f1   ; todo como estaba
	exx			;49f2
	ex af,af'			;49f3   ; y lo recupera
	pop iy		;49f4
	pop ix		;49f6
	pop hl			;49f8
	pop de			;49f9
	pop bc			;49fa
	pop af			;49fb
	ei			;49fc   ; y vuelve a lo suyo
	ret			;49fd

; ----------------------------------------------------------------------
; DATOS salto_a_la_de_antes: JP C12Ch
;   0x49fe..0x4a01  (3 bytes)
DATA_salto_a_la_de_antes:
	defb 0c3h,02ch,0c1h	; 49fe

; ======================================================================
; CODIGO 0x4a01..0x4e75  (1140 bytes)
; ======================================================================


dibuja_los_robots:
	di			;4a01
	push bc			;4a02
	push de			;4a03
	push hl			;4a04
	ld a,0ffh		;4a05   ; que la interrupcion no los mande
	ld (0c2cbh),a		;4a07   ; si los sprites no deben mandarse
	ld ix,0c585h		;4a0a   ; el azul: la columna
	ld iy,0c3cfh		;4a0e   ; sus disparos
	ld b,002h		;4a12   ; los dos
dibuja_un_robot:
	push bc			;4a14
	ld a,(ix+002h)		;4a15   ; a donde apunta; los bits 6 y 7, si anda
	ld b,0f0h		;4a18   ; el fusil, un poco mas arriba
	add a,a			;4a1a   ; la direccion, en la mitad de arriba
	add a,a			;4a1b
	add a,a			;4a1c
	add a,a			;4a1d
	jr nc,retroceso_del_fusil		;4a1e
	sub 010h		;4a20
	ld b,010h		;4a22   ; o mas abajo
retroceso_del_fusil:
	ld c,a			;4a24
	and 0f0h		;4a25
	jr z,su_color		;4a27
	cp 0f0h		;4a29
	jr z,su_color		;4a2b
	ld a,(iy+009h)		;4a2d   ; lo que falta para poder tirar otro
	cp 0a0h		;4a30   ; acaba de disparar
	jr nc,corrido		;4a32
	ld b,000h		;4a34   ; no se mueve
corrido:
	ld a,c			;4a36
	add a,b			;4a37
su_color:
	ld b,a			;4a38
	ld a,(ix+009h)		;4a39   ; el color de su fusil
	and 00fh		;4a3c
	or b			;4a3e
	ld b,a			;4a3f
	ld d,(ix+000h)		;4a40   ; su columna
	ld a,(ix+001h)		;4a43   ; su linea
	add a,01fh		;4a46   ; un margen
	ld e,a			;4a48
	ld c,(ix+008h)		;4a49   ; sus dos colores
	ld a,(ix+019h)		;4a4c   ; si es una bola
	and a			;4a4f
	jr z,un_robot		;4a50   ; es un robot
	ld (ix+00dh),00dh		;4a52   ; su postura
	ld b,(ix+002h)		;4a56   ; a donde apunta; los bits 6 y 7, si anda
	call dibuja_una_bola		;4a59   ; una bola
	jp apunta_su_boca		;4a5c
un_robot:
	call elige_la_postura		;4a5f   ; que postura tiene
	call monta_un_robot		;4a62   ; y se monta
apunta_su_boca:
	ld (ix+00ah),d		;4a65   ; la columna de la boca del fusil
	ld (ix+00bh),e		;4a68   ; la linea de la boca del fusil
	ld (ix+00ch),a		;4a6b   ; el dibujo de su disparo
	pop bc			;4a6e
	ld de,00020h		;4a6f   ; el otro robot
	add ix,de		;4a72   ; la siguiente
	ld de,00010h		;4a74   ; y su disparo
	add iy,de		;4a77
	djnz dibuja_un_robot		;4a79
	xor a			;4a7b
	ld (0c2cbh),a		;4a7c   ; si los sprites no deben mandarse
	pop hl			;4a7f
	pop de			;4a80
	pop bc			;4a81
	ei			;4a82
	ret			;4a83
elige_la_postura:
	push hl			;4a84
	ld l,(ix+007h)		;4a85   ; como esta: 80h, lo lleva el ordenador; 8, agachado; 4, ha caido
	bit 2,l		;4a88   ; ha caido
	jp z,mira_las_demas		;4a8a
	ld a,006h		;4a8d   ; cae hacia atras
	bit 4,(ix+002h)		;4a8f   ; a donde apunta; los bits 6 y 7, si anda
	jr nz,cae_de_espaldas		;4a93
	neg		;4a95   ; cambia de signo
cae_de_espaldas:
	push de			;4a97
	push af			;4a98
	add a,(ix+000h)		;4a99   ; su columna
	ld d,a			;4a9c
	ld e,(ix+001h)		;4a9d   ; su linea
	call que_hay_ahi		;4aa0   ; que hay ahi
	pop de			;4aa3
	ld a,(0ec49h)		;4aa4   ; desde que caracter paran los disparos
	dec a			;4aa7
	cp (hl)			;4aa8   ; una pared
	jr nc,tumbado		;4aa9
	ld a,d			;4aab
	neg		;4aac   ; cambia de signo
	add a,(ix+000h)		;4aae   ; su columna
	ld (ix+000h),a		;4ab1   ; su columna
tumbado:
	pop de			;4ab4
	ld h,00ch		;4ab5   ; la ultima
	jp apunta_la_postura		;4ab7
mira_las_demas:
	ld h,009h		;4aba   ; recibiendo un golpe
	ld a,(ix+005h)		;4abc   ; lo que le queda de empujon
	and 00fh		;4abf
	cp 002h		;4ac1   ; aun le dura
	jp nc,apunta_la_postura		;4ac3
	ld h,00ah		;4ac6   ; dando una patada
	ld a,l			;4ac8
	and 030h		;4ac9   ; la acaba de dar
	jp nz,apunta_la_postura		;4acb
	ld h,008h		;4ace   ; cayendo de un salto
	ld a,l			;4ad0
	and 003h		;4ad1   ; acaba de tocar el suelo
	jp nz,apunta_la_postura		;4ad3
	ld h,007h		;4ad6   ; en el aire
	ld a,(ix+003h)		;4ad8   ; el salto: FFh, en el suelo
	inc a			;4adb
	jp nz,apunta_la_postura		;4adc
	ld h,00bh		;4adf   ; agachado
	bit 3,l		;4ae1   ; lo esta
	jp nz,apunta_la_postura		;4ae3
	ld a,(ix+002h)		;4ae6   ; a donde apunta; los bits 6 y 7, si anda
	and 060h		;4ae9   ; anda
	jr z,de_pie		;4aeb
	ld a,(ix+002h)		;4aed   ; a donde apunta; los bits 6 y 7, si anda
	and 0c0h		;4af0
	rlca			;4af2   ; los bits altos, abajo
	rlca			;4af3
	ld h,a			;4af4
	ld a,(ix+002h)		;4af5   ; a donde apunta; los bits 6 y 7, si anda
	rrca			;4af8   ; hacia donde mira y hacia donde va
	rrca			;4af9
	rrca			;4afa
	xor h			;4afb
	and 002h		;4afc
	add a,003h		;4afe   ; de la 3 a la 6
	ld h,a			;4b00
	ld a,(ix+004h)		;4b01   ; la cuenta de los pasos
	rrca			;4b04
	and 001h		;4b05   ; con un pie o con el otro
	add a,h			;4b07
	ld h,a			;4b08
	jp apunta_la_postura		;4b09
de_pie:
	ld a,(ix+002h)		;4b0c   ; a donde apunta; los bits 6 y 7, si anda
	and 00fh		;4b0f
	ld h,001h		;4b11   ; apuntando a lo alto
	and a			;4b13
	jr z,apunta_la_postura		;4b14
	ld h,000h		;4b16   ; apuntando de frente
	cp 007h		;4b18   ; de lado
	jr c,apunta_la_postura		;4b1a
	cp 00ah		;4b1c   ; hacia abajo
	jr nc,apunta_la_postura		;4b1e
	ld h,002h		;4b20   ; apuntando al suelo
apunta_la_postura:
	ld a,h			;4b22
	ld (ix+00dh),a		;4b23   ; su postura
	push af			;4b26
	push de			;4b27
	ld hl,05d04h		;4b28   ; el sitio que ocupa
	add a,a			;4b2b   ; por 4
	add a,a			;4b2c
	ld e,a			;4b2d
	ld d,000h		;4b2e
	add hl,de			;4b30
	ld a,(hl)			;4b31
	ld (ix+010h),a		;4b32   ; donde empieza su cuerpo, a lo ancho
	inc hl			;4b35
	ld a,(hl)			;4b36
	ld (ix+011h),a		;4b37   ; donde empieza su cuerpo, a lo alto
	inc hl			;4b3a
	ld a,(hl)			;4b3b
	ld (ix+012h),a		;4b3c   ; el ancho de su cuerpo
	inc hl			;4b3f
	ld a,(hl)			;4b40
	ld (ix+013h),a		;4b41   ; el alto de su cuerpo
	pop de			;4b44
	pop af			;4b45
	pop hl			;4b46
	ret			;4b47
manda_los_sprites:		; nadie la llama
	ld hl,0c134h		;4b48   ; los sprites de los disparos
	ld de,01f80h		;4b4b
	ld bc,00080h		;4b4e
	call de_la_RAM_al_video		;4b51
	ret			;4b54
cambia_un_sprite:		; nadie la llama
	push hl			;4b55
	ld hl,01f80h		;4b56
	add a,a			;4b59   ; por 4
	add a,a			;4b5a
	add a,l			;4b5b
	jr nc,manda_ese_sprite		;4b5c
	inc h			;4b5e
manda_ese_sprite:
	ld l,a			;4b5f
	ld (0c12fh),de		;4b60   ; un sprite, para mandarlo
	ld (0c131h),bc		;4b64   ; un sprite, para mandarlo
	ld bc,00004h		;4b68   ; cuatro bytes
	ld de,0c12fh		;4b6b   ; un sprite, para mandarlo
	ex de,hl			;4b6e
	call de_la_RAM_al_video		;4b6f
	pop hl			;4b72
	ret			;4b73
manda_los_sprites_2:		; cada vez desde otro sitio, para que parpadeen y no falten
	ld hl,(0c2a6h)		;4b74   ; por donde empieza esta vez
	ld bc,00008h		;4b77   ; dos mas alla
	add hl,bc			;4b7a
	ex de,hl			;4b7b
	ld hl,(0c2a4h)		;4b7c   ; donde va el sprite siguiente
	dec hl			;4b7f
	and a			;4b80
	sbc hl,de		;4b81   ; se ha pasado del final
	jr nc,desde_el_principio		;4b83
	ld de,0c13ch		;4b85   ; los sprites, conforme se preparan
desde_el_principio:
	ld (0c2a6h),de		;4b88   ; por donde empieza esta vez
	ld hl,(0c2a4h)		;4b8c   ; donde va el sprite siguiente
	ld de,0c13ch		;4b8f   ; los sprites, conforme se preparan
	and a			;4b92
	sbc hl,de		;4b93
	ret c			;4b95   ; no hay ninguno
	ret z			;4b96   ; o esta vacia
	ld b,h			;4b97
	ld c,l			;4b98
	push bc			;4b99
	ex de,hl			;4b9a
	ld de,0c1b4h		;4b9b   ; los sprites, para mandarlos
	ldir		;4b9e
	pop bc			;4ba0
	push bc			;4ba1
	ld hl,0c13ch		;4ba2   ; los sprites, conforme se preparan
	ldir		;4ba5
	ld hl,0c134h		;4ba7   ; los sprites de los disparos
	ld de,01f80h		;4baa
	ld bc,00008h		;4bad   ; primero, los disparos
	call de_la_RAM_al_video		;4bb0
	di			;4bb3
	ld hl,(0c2a6h)		;4bb4   ; por donde empieza esta vez
	ld bc,0c13ch		;4bb7   ; los sprites, conforme se preparan
	and a			;4bba
	sbc hl,bc		;4bbb
	ld bc,0c1b4h		;4bbd   ; los sprites, para mandarlos
	add hl,bc			;4bc0
	ld de,01f88h		;4bc1
	pop bc			;4bc4
	push hl			;4bc5
	push de			;4bc6
	push bc			;4bc7
	add hl,bc			;4bc8
	ex de,hl			;4bc9
	ld hl,0c2a9h		;4bca   ; los ocho sprites de los de arriba
	ld bc,00020h		;4bcd   ; detras, los de arriba
	ldir		;4bd0   ; 32 bytes
	ex de,hl			;4bd2
	ld (hl),0d0h		;4bd3   ; y ahi se acaba
	pop bc			;4bd5
	pop de			;4bd6
	pop hl			;4bd7
	ld bc,00078h		;4bd8
	call de_la_RAM_al_video		;4bdb
	di			;4bde
	ret			;4bdf
un_destello:		; d y e, donde; b y c, de que colores
	ld a,(0c2a8h)		;4be0   ; cuantos destellos van en este cuadro
	inc a			;4be3
	cp 003h		;4be4   ; dos por cuadro
	ret nc			;4be6
	ld (0c2a8h),a		;4be7   ; cuantos destellos van en este cuadro
	di			;4bea
	ld a,0ffh		;4beb   ; que la interrupcion espere
	ld (0c115h),a		;4bed   ; si se esta usando el video
	push hl			;4bf0
	ld hl,(0c2a4h)		;4bf1   ; donde va el sprite siguiente
	ld (hl),e			;4bf4
	inc hl			;4bf5
	ld (hl),d			;4bf6
	inc hl			;4bf7
	ld (hl),0a8h		;4bf8   ; un dibujo
	inc hl			;4bfa
	ld (hl),c			;4bfb
	inc hl			;4bfc
	ld (hl),e			;4bfd
	inc hl			;4bfe
	ld (hl),d			;4bff
	inc hl			;4c00
	ld (hl),0ach		;4c01   ; y otro encima
	inc hl			;4c03
	ld (hl),b			;4c04
	inc hl			;4c05
	ld (0c2a4h),hl		;4c06   ; donde va el sprite siguiente
	call manda_los_sprites_2		;4c09   ; los manda ya
	pop de			;4c0c
	xor a			;4c0d
	ld (0c115h),a		;4c0e   ; si se esta usando el video
	ei			;4c11
	ret			;4c12
monta_un_robot:		; a, la postura; b y c, colores; d y e, donde
	push bc			;4c13
	push hl			;4c14
	push ix		;4c15
	push iy		;4c17
	cp 00dh		;4c19   ; no hay mas
	jp nc,robot_montado		;4c1b
	push bc			;4c1e
	exx			;4c1f
	add a,a			;4c20   ; por 8
	add a,a			;4c21
	add a,a			;4c22
	ld l,a			;4c23
	ld h,000h		;4c24
	ld bc,04e75h		;4c26   ; ocho bytes cada una
	add hl,bc			;4c29
	push hl			;4c2a
	pop ix		;4c2b
	pop bc			;4c2d
	ld de,0c2cch		;4c2e   ; el robot, montandose
	ld a,(ix+000h)		;4c31   ; el dibujo de las piernas
	bit 7,b		;4c34   ; mirando al otro lado
	jr z,las_piernas		;4c36
	inc a			;4c38   ; el dibujo de al lado
las_piernas:
	call trae_dos_dibujos		;4c39   ; las trae
	ld a,(ix+003h)		;4c3c   ; el dibujo del cuerpo
	bit 7,b		;4c3f   ; mirando al otro lado
	jr z,el_cuerpo		;4c41
	inc a			;4c43
el_cuerpo:
	call trae_dos_dibujos		;4c44   ; lo trae
	ld a,(ix+006h)		;4c47   ; donde va el fusil
	inc a			;4c4a
	jp z,manda_el_robot		;4c4b   ; esta postura no lleva fusil
	ld a,b			;4c4e
	and 0f0h		;4c4f   ; a donde apunta
	ld b,a			;4c51
	ld de,07d18h		;4c52   ; las puntas
	rrca			;4c55
	add a,e			;4c56
	ld e,a			;4c57
	ld a,d			;4c58
	adc a,000h		;4c59
	ld d,a			;4c5b
	ld hl,0c32ch		;4c5c   ; donde se pinta el fusil
	ld a,b			;4c5f
	ld c,000h		;4c60   ; a la izquierda
	bit 7,a		;4c62
	jr nz,arriba_o_abajo		;4c64
	ld c,010h		;4c66   ; o a la derecha
arriba_o_abajo:
	cp 040h		;4c68   ; hacia abajo
	jr c,donde_va_el_fusil		;4c6a
	cp 0c0h		;4c6c   ; o hacia arriba
	jr nc,donde_va_el_fusil		;4c6e
	ld a,c			;4c70
	add a,006h		;4c71   ; seis lineas mas
	ld c,a			;4c73
donde_va_el_fusil:
	ld a,c			;4c74
	add a,(ix+006h)		;4c75   ; donde va el fusil
	add a,l			;4c78
	ld l,a			;4c79
	ld a,h			;4c7a
	adc a,000h		;4c7b
	ld h,a			;4c7d
	ld c,008h		;4c7e   ; ocho lineas
una_linea_de_fusil:
	ld a,(de)			;4c80
	or (hl)			;4c81   ; encima del cuerpo
	ld (hl),a			;4c82
	inc hl			;4c83
	inc de			;4c84
	dec c			;4c85
	jr nz,una_linea_de_fusil		;4c86
manda_el_robot:
	ld a,(0c3cch)		;4c88   ; cual de los dos juegos de dibujos toca
	inc a			;4c8b
	and 001h		;4c8c   ; dos juegos, para no verlo a medias
	ld (0c3cch),a		;4c8e   ; cual de los dos juegos de dibujos toca
	push af			;4c91
	ld l,000h		;4c92
	srl a		;4c94   ; entre 2
	rr l		;4c96
	ld h,a			;4c98
	ld bc,03800h		;4c99   ; los dibujos de los sprites
	add hl,bc			;4c9c
	ex de,hl			;4c9d
	ld hl,0c2cch		;4c9e   ; el robot, montandose
	ld bc,00080h		;4ca1   ; cuatro
	call de_la_RAM_al_video		;4ca4
	di			;4ca7
	exx			;4ca8
	pop af			;4ca9
	add a,a			;4caa   ; por 16
	add a,a			;4cab
	add a,a			;4cac
	add a,a			;4cad
	push af			;4cae
	ld iy,(0c2a4h)		;4caf   ; donde va el sprite siguiente
	ld a,c			;4cb3
	and 00fh		;4cb4   ; un color
	ld (iy+003h),a		;4cb6   ; el color del sprite 1
	ld (iy+00bh),a		;4cb9   ; el color del sprite 3
	ld a,c			;4cbc
	and 0f0h		;4cbd   ; y el otro
	rrca			;4cbf
	rrca			;4cc0
	rrca			;4cc1
	rrca			;4cc2
	ld (iy+007h),a		;4cc3   ; el color del sprite 2
	ld (iy+00fh),a		;4cc6   ; el color del sprite 4
	ld a,(ix+002h)		;4cc9   ; lo que se corren, a lo alto
	add a,e			;4ccc
	ld (iy+000h),a		;4ccd   ; la linea del sprite 1
	ld (iy+004h),a		;4cd0   ; la linea del sprite 2
	ld a,(ix+001h)		;4cd3   ; lo que se corren, a lo ancho
	bit 7,b		;4cd6
	jr z,columna_de_las_piernas		;4cd8
	neg		;4cda   ; al reves
	sub 010h		;4cdc
columna_de_las_piernas:
	add a,d			;4cde
	cp 0f8h		;4cdf   ; por la izquierda de la pantalla
	jr c,linea_de_las_piernas		;4ce1
	add a,020h		;4ce3   ; treinta y dos puntos
	set 7,(iy+003h)		;4ce5   ; el color del sprite 1
	set 7,(iy+007h)		;4ce9   ; el color del sprite 2
linea_de_las_piernas:
	ld (iy+001h),a		;4ced   ; la columna del sprite 1
	ld (iy+005h),a		;4cf0   ; la columna del sprite 2
	ld a,(ix+005h)		;4cf3   ; lo que se corre, a lo alto
	add a,e			;4cf6
	ld (iy+008h),a		;4cf7   ; la linea del sprite 3
	ld (iy+00ch),a		;4cfa   ; la linea del sprite 4
	ld a,(ix+004h)		;4cfd   ; lo que se corre, a lo ancho
	bit 7,b		;4d00
	jr z,columna_del_cuerpo		;4d02
	neg		;4d04   ; al reves
	sub 010h		;4d06
columna_del_cuerpo:
	add a,d			;4d08
	cp 0f8h		;4d09   ; por la izquierda de la pantalla
	jr c,numero_de_los_dibujos		;4d0b
	add a,020h		;4d0d   ; treinta y dos puntos
	set 7,(iy+00bh)		;4d0f   ; el color del sprite 3
	set 7,(iy+00fh)		;4d13   ; el color del sprite 4
numero_de_los_dibujos:
	ld (iy+009h),a		;4d17   ; la columna del sprite 3
	ld (iy+00dh),a		;4d1a   ; la columna del sprite 4
	pop af			;4d1d
	ld (iy+006h),a		;4d1e   ; el dibujo del sprite 2
	add a,004h		;4d21
	ld (iy+002h),a		;4d23   ; el dibujo del sprite 1
	add a,004h		;4d26
	ld (iy+00eh),a		;4d28   ; el dibujo del sprite 4
	add a,004h		;4d2b
	ld (iy+00ah),a		;4d2d   ; el dibujo del sprite 3
	ld a,(ix+006h)		;4d30   ; donde va el fusil
	inc a			;4d33
	jr z,cuatro_sprites		;4d34   ; no lleva fusil
	ld a,b			;4d36
	and 00fh		;4d37   ; su color
	jr z,cuatro_sprites		;4d39
	ld (iy+013h),a		;4d3b   ; el color del sprite 5
	ld hl,04eddh		;4d3e   ; por direcciones
	ld a,b			;4d41
	and 0f0h		;4d42
	rrca			;4d44
	rrca			;4d45
	ld c,a			;4d46
	ld b,000h		;4d47
	add hl,bc			;4d49
	ld a,(hl)			;4d4a
	inc hl			;4d4b
	add a,(iy+009h)		;4d4c   ; la columna del sprite 3
	ld (iy+011h),a		;4d4f   ; la columna del sprite 5
	ld d,a			;4d52
	ld a,(hl)			;4d53
	inc hl			;4d54
	add a,(iy+008h)		;4d55   ; la linea del sprite 3
	add a,(ix+006h)		;4d58   ; donde va el fusil
	ld (iy+010h),a		;4d5b   ; la linea del sprite 5
	ld e,a			;4d5e
	ld a,(hl)			;4d5f
	inc hl			;4d60
	ld (iy+012h),a		;4d61   ; el dibujo del sprite 5
	ld (iy+014h),0c0h		;4d64   ; la linea del sprite 6
	ld a,(hl)			;4d68
	ld bc,00008h		;4d69
	add iy,bc		;4d6c   ; la siguiente
cuatro_sprites:
	ld bc,00010h		;4d6e   ; cuatro bytes cada uno
	add iy,bc		;4d71   ; la siguiente
	ld (0c2a4h),iy		;4d73   ; donde va el sprite siguiente
robot_montado:
	pop iy		;4d77
	pop ix		;4d79
	pop hl			;4d7b
	pop bc			;4d7c
	ret			;4d7d
trae_dos_dibujos:		; a, cuales
	push bc			;4d7e
	ld l,000h		;4d7f
	srl a		;4d81   ; entre 2
	rr l		;4d83
	srl a		;4d85   ; entre 2
	rr l		;4d87
	ld h,a			;4d89
	ld bc,0d858h		;4d8a   ; un hueco grande de trabajo
	add hl,bc			;4d8d
	ld bc,00040h		;4d8e   ; dos sprites
	ldir		;4d91   ; 64 bytes
	pop bc			;4d93
	ret			;4d94
dibuja_los_de_arriba:
	push bc			;4d95
	push de			;4d96
	push hl			;4d97
	push ix		;4d98
	call dibujos_de_los_robots		;4d9a   ; los dibujos de los robots
	ld hl,0c13ch		;4d9d   ; los sprites, conforme se preparan
	ld (0c2a4h),hl		;4da0   ; donde va el sprite siguiente
	ld a,001h		;4da3
	ld (0c3cch),a		;4da5   ; cual de los dos juegos de dibujos toca
	ld de,04815h		;4da8   ; el azul, a la izquierda
	ld b,040h		;4dab   ; mirando a la derecha
	ld a,(0c58dh)		;4dad   ; los colores del azul
	ld c,a			;4db0
	ld a,000h		;4db1
	call monta_un_robot		;4db3   ; lo monta
	ld hl,0c2cch		;4db6   ; el robot, montandose
	ld de,03900h		;4db9
	ld bc,00080h		;4dbc
	call de_la_RAM_al_video		;4dbf
	ld de,0b815h		;4dc2   ; el rojo, a la derecha
	ld b,0b0h		;4dc5   ; mirando a la izquierda
	ld a,(0c5adh)		;4dc7   ; los colores del rojo
	ld c,a			;4dca
	ld a,000h		;4dcb
	call monta_un_robot		;4dcd   ; lo monta
	ld hl,0c2cch		;4dd0   ; el robot, montandose
	ld de,03980h		;4dd3
	ld bc,00080h		;4dd6
	call de_la_RAM_al_video		;4dd9
	ld hl,0c13ch		;4ddc   ; los sprites, conforme se preparan
	ld de,0c2a9h		;4ddf   ; los ocho sprites de los de arriba
	ld bc,00020h		;4de2   ; 32 bytes
	ldir		;4de5   ; 32 bytes
	ld hl,0c2abh		;4de7   ; los ocho sprites de los de arriba
	ld b,008h		;4dea   ; sus ocho sprites
su_dibujo:
	ld a,(hl)			;4dec   ; los ocho sprites de los de arriba
	cp 0b0h		;4ded   ; los fusiles, no
	jr nc,el_siguiente		;4def
	add a,020h		;4df1   ; en otro sitio
el_siguiente:
	ld (hl),a			;4df3   ; los ocho sprites de los de arriba
	inc hl			;4df4   ; cuatro bytes por sprite
	inc hl			;4df5
	inc hl			;4df6
	inc hl			;4df7
	djnz su_dibujo		;4df8
	pop ix		;4dfa
	pop hl			;4dfc
	pop de			;4dfd
	pop bc			;4dfe
	ret			;4dff
dibuja_una_bola:
	push bc			;4e00
	push hl			;4e01
	push ix		;4e02
	ld ix,(0c2a4h)		;4e04   ; donde va el sprite siguiente
	ld a,c			;4e08
	and 00fh		;4e09
	ld (ix+007h),a		;4e0b   ; el color del sprite 2
	ld a,c			;4e0e
	rrca			;4e0f
	rrca			;4e10
	rrca			;4e11
	rrca			;4e12
	and 00fh		;4e13
	ld (ix+003h),a		;4e15   ; el color del sprite 1
	ld a,e			;4e18
	sub 009h		;4e19
	ld (ix+000h),a		;4e1b   ; la linea del sprite 1
	ld (ix+004h),a		;4e1e   ; la linea del sprite 2
	ld a,d			;4e21
	sub 008h		;4e22
	ld (ix+001h),a		;4e24   ; la columna del sprite 1
	ld (ix+005h),a		;4e27   ; la columna del sprite 2
	ld (ix+006h),0f0h		;4e2a   ; su dibujo
	ld a,b			;4e2e
	and 00fh		;4e2f
	add a,a			;4e31   ; por 4
	add a,a			;4e32
	add a,0b0h		;4e33   ; el brillo, segun a donde mire
	ld (ix+002h),a		;4e35   ; el dibujo del sprite 1
	ld (ix+008h),0c0h		;4e38   ; los demas, fuera
	ld (ix+00ch),0c0h		;4e3c   ; la linea del sprite 4
	ld bc,00010h		;4e40
	add ix,bc		;4e43
	ld (0c2a4h),ix		;4e45   ; donde va el sprite siguiente
	ld a,d			;4e49
	sub 008h		;4e4a
	ld d,a			;4e4c
	ld a,e			;4e4d
	sub 008h		;4e4e
	ld e,a			;4e50
	pop ix		;4e51
	ld hl,05d38h		;4e53   ; lo que ocupa: mucho menos
	ld a,(hl)			;4e56
	inc hl			;4e57
	ld (ix+010h),a		;4e58   ; donde empieza su cuerpo, a lo ancho
	ld a,(hl)			;4e5b
	inc hl			;4e5c
	ld (ix+011h),a		;4e5d   ; donde empieza su cuerpo, a lo alto
	ld a,(hl)			;4e60
	inc hl			;4e61
	ld (ix+012h),a		;4e62   ; el ancho de su cuerpo
	ld a,(hl)			;4e65
	ld (ix+013h),a		;4e66   ; el alto de su cuerpo
	ld a,(ix+002h)		;4e69   ; a donde apunta; los bits 6 y 7, si anda
	and 007h		;4e6c   ; ocho direcciones
	add a,a			;4e6e   ; por 4
	add a,a			;4e6f
	add a,080h		;4e70
	pop hl			;4e72
	pop bc			;4e73
	ret			;4e74

; ----------------------------------------------------------------------
; DATOS posturas: Trece: que dos sprites, donde, y el fusil
;   0x4e75..0x4edd  (104 bytes)
DATA_posturas:
	defb 00ch,0f9h,000h,004h,0f7h,0f0h,000h,000h,00ch,0f8h,000h,002h,0f4h,0f0h,001h,000h	; 4e75  ................
	defb 00ch,0f8h,000h,006h,0f9h,0f0h,000h,000h,010h,0f6h,000h,006h,0f9h,0f0h,000h,000h	; 4e85  ................
	defb 00eh,0f7h,000h,006h,0f9h,0f0h,000h,000h,014h,0f8h,000h,004h,0f7h,0f0h,000h,000h	; 4e95  ................
	defb 012h,0f9h,000h,004h,0f7h,0f0h,000h,000h,01ah,0f8h,000h,004h,0f7h,0f0h,000h,000h	; 4ea5  ................
	defb 016h,0f8h,000h,00ah,0f8h,0f0h,000h,000h,01ch,0fch,0fdh,002h,0f4h,0f0h,001h,000h	; 4eb5  ................
	defb 020h,0fdh,0fah,00ah,0f8h,0f0h,000h,000h,018h,0f8h,004h,008h,0f8h,0f4h,002h,000h	; 4ec5   ...............
	defb 01eh,002h,0fdh,000h,0f2h,0fdh,0ffh,000h	; 4ed5  ........

; ----------------------------------------------------------------------
; DATOS fusiles: Dieciseis direcciones: cuanto se corre y que dibujo
;   0x4edd..0x4f1d  (64 bytes)
DATA_fusiles:
	defb 0ffh,0f5h,040h,080h,004h,0f7h,044h,084h,006h,0f7h,048h,088h,00ah,0f9h,04ch,08ch	; 4edd  ..@...D...H...L.
	defb 00bh,0fdh,050h,090h,009h,002h,054h,094h,009h,005h,058h,098h,006h,008h,05ch,09ch	; 4eed  ..P...T...X...\.
	defb 0f9h,008h,060h,084h,0f6h,005h,064h,088h,0f7h,002h,068h,08ch,0f4h,0fdh,06ch,090h	; 4efd  ..`...d...h...l.
	defb 0f6h,0f9h,070h,094h,0f9h,0f7h,074h,098h,0fbh,0f7h,078h,09ch,000h,0f5h,07ch,080h	; 4f0d  ..p...t...x...|.

; ======================================================================
; CODIGO 0x4f1d..0x4f82  (101 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LOS DISPAROS =====
; ----------------------------------------------------------------------
dispara:		; a, quien; b, hacia donde; h y l, desde donde
	push bc			;4f1d
	push de			;4f1e
	push hl			;4f1f
	push ix		;4f20
	ld ix,0c3cfh		;4f22   ; el disparo del azul
	rrca			;4f26
	jr nc,mira_si_puede		;4f27
	ld ix,0c3dfh		;4f29   ; el del rojo
mira_si_puede:
	ex af,af'			;4f2d   ; lo guarda en los de repuesto
	ld a,(ix+004h)		;4f2e   ; hacia donde va; FFh, ninguno
	and 0f0h		;4f31
	jp z,acaba_el_disparo		;4f33   ; el suyo aun vuela
	ld a,(ix+009h)		;4f36   ; lo que falta para poder tirar otro
	and a			;4f39
	jp nz,acaba_el_disparo		;4f3a   ; o acaba de tirar
	ld a,l			;4f3d
	cp 0e0h		;4f3e   ; por encima de la pantalla
	jp nc,acaba_el_disparo		;4f40
	ld (ix+005h),h		;4f43   ; su columna
	ld (ix+006h),l		;4f46   ; su linea
	ld (ix+007h),000h		;4f49   ; la cuenta del color
	ld (ix+002h),000h		;4f4d   ; la fraccion a lo ancho
	ld (ix+003h),000h		;4f51   ; la fraccion a lo alto
	ld (ix+009h),0c0h		;4f55   ; hasta el siguiente
	ld a,b			;4f59
	and 00fh		;4f5a
	ld (ix+004h),a		;4f5c   ; hacia donde va; FFh, ninguno
	ld (ix+008h),c		;4f5f   ; su dibujo
	ld hl,04f82h		;4f62   ; lo que avanza, por direcciones
	add a,a			;4f65   ; por 2
	and 00eh		;4f66
	ld c,a			;4f68
	ld b,000h		;4f69
	add hl,bc			;4f6b
	ld b,(hl)			;4f6c
	inc hl			;4f6d
	ld c,(hl)			;4f6e
	ld (ix+000h),b		;4f6f   ; lo que avanza a lo ancho
	ld (ix+001h),c		;4f72   ; lo que avanza a lo alto
	ld hl,06842h		;4f75   ; el sonido
	call efecto		;4f78   ; hl, cual
	scf			;4f7b   ; ha disparado
acaba_el_disparo:
	pop ix		;4f7c
	pop hl			;4f7e
	pop de			;4f7f
	pop bc			;4f80
	ret			;4f81

; ----------------------------------------------------------------------
; DATOS velocidad_del_disparo: Ocho direcciones
;   0x4f82..0x4f92  (16 bytes)
DATA_velocidad_del_disparo:
	defb 000h,080h,030h,076h,05ah,05ah,076h,030h,080h,000h,076h,030h,05ah,05ah,030h,076h	; 4f82  ..0vZZv0..v0ZZ0v

; ======================================================================
; CODIGO 0x4f92..0x508b  (249 bytes)
; ======================================================================


salta_en_pedazos:		; h y l, desde donde
	push bc			;4f92
	push de			;4f93
	push hl			;4f94
	ld a,h			;4f95
	add a,008h		;4f96
	ld h,a			;4f98
	ld a,l			;4f99
	sub 018h		;4f9a
	ld l,a			;4f9c
	ld b,010h		;4f9d   ; dieciseis, uno por direccion
	ld ix,0c477h		;4f9f   ; los dieciseis trozos del que estalla
un_pedazo:
	push hl			;4fa3
	ld (ix+005h),h		;4fa4   ; su columna
	ld (ix+006h),l		;4fa7   ; su linea
	ld (ix+002h),000h		;4faa   ; la fraccion a lo ancho
	ld (ix+003h),000h		;4fae   ; la fraccion a lo alto
	ld a,b			;4fb2
	and 00fh		;4fb3
	ld (ix+004h),a		;4fb5   ; hacia donde va; FFh, ninguno
	push bc			;4fb8
	ld hl,04f82h		;4fb9
	add a,a			;4fbc   ; por 2
	and 00eh		;4fbd
	ld c,a			;4fbf
	ld b,000h		;4fc0   ; 0 veces
	add hl,bc			;4fc2
	ld b,(hl)			;4fc3
	inc hl			;4fc4
	ld c,(hl)			;4fc5
	ld (ix+000h),b		;4fc6   ; lo que avanza a lo ancho
	ld (ix+001h),c		;4fc9   ; lo que avanza a lo alto
	pop bc			;4fcc
	pop hl			;4fcd
	ld de,00010h		;4fce
	add ix,de		;4fd1   ; la siguiente
	djnz un_pedazo		;4fd3
	pop hl			;4fd5
	pop de			;4fd6
	pop bc			;4fd7
	ret			;4fd8
mueve_los_dos_disparos:
	ld a,002h		;4fd9   ; los dos
	ld ix,0c3cfh		;4fdb   ; el disparo del azul
	ld hl,0c134h		;4fdf   ; los sprites de los disparos
mueve_un_disparo:
	ex af,af'			;4fe2   ; lo guarda en los de repuesto
	ld a,(ix+009h)		;4fe3   ; lo que falta para poder tirar otro
	and a			;4fe6
	jr z,si_vuela		;4fe7
	dec (ix+009h)		;4fe9   ; lo que falta para poder tirar otro
si_vuela:
	ld a,(ix+004h)		;4fec   ; hacia donde va; FFh, ninguno
	and 0f0h		;4fef
	jp nz,esconde_el_disparo		;4ff1   ; no
	ld c,000h		;4ff4
	ld a,(ix+002h)		;4ff6   ; la fraccion a lo ancho
	add a,(ix+000h)		;4ff9   ; lo que avanza a lo ancho
	ld (ix+002h),a		;4ffc   ; la fraccion a lo ancho
	jp p,a_lo_alto		;4fff   ; aun no cambia de punto
	inc c			;5002
	and 07fh		;5003
	ld (ix+002h),a		;5005   ; la fraccion a lo ancho
	ld a,(ix+004h)		;5008   ; hacia donde va; FFh, ninguno
	cp 008h		;500b   ; hacia la derecha o hacia la izquierda
	jr nc,a_la_izquierda		;500d
	call un_punto_a_la_derecha		;500f
	jr a_lo_alto		;5012
a_la_izquierda:
	call un_punto_a_la_izquierda		;5014
a_lo_alto:
	ld a,(ix+003h)		;5017   ; la fraccion a lo alto
	add a,(ix+001h)		;501a   ; lo que avanza a lo alto
	ld (ix+003h),a		;501d   ; la fraccion a lo alto
	jp p,pinta_el_disparo		;5020   ; aun no cambia de punto
	and 07fh		;5023
	ld (ix+003h),a		;5025   ; la fraccion a lo alto
	inc c			;5028
	ld a,(ix+004h)		;5029   ; hacia donde va; FFh, ninguno
	add a,004h		;502c   ; un cuarto de vuelta
	and 00fh		;502e
	cp 008h		;5030   ; hacia arriba o hacia abajo
	jr nc,hacia_abajo		;5032
	call sube_un_punto		;5034
	jr pinta_el_disparo		;5037
hacia_abajo:
	call baja_un_punto		;5039
pinta_el_disparo:
	ld a,(ix+004h)		;503c   ; hacia donde va; FFh, ninguno
	and 0f0h		;503f
	jr nz,esconde_el_disparo		;5041   ; se ha salido
	ld a,(ix+006h)		;5043   ; su linea
	add a,007h		;5046   ; su margen
	ld (hl),a			;5048
	inc hl			;5049
	ld a,(ix+005h)		;504a   ; su columna
	ld b,000h		;504d
	sub 008h		;504f   ; lo mismo
	jr nc,su_color_2		;5051
	ld b,080h		;5053   ; por la izquierda de la pantalla
	add a,020h		;5055
su_color_2:
	ld (hl),a			;5057
	inc hl			;5058
	ld a,(ix+008h)		;5059   ; su dibujo
	ld (hl),a			;505c
	inc hl			;505d
	ld a,(ix+007h)		;505e   ; la cuenta del color
	inc a			;5061
	and 007h		;5062   ; ocho colores que se turnan
	ld (ix+007h),a		;5064   ; la cuenta del color
	push hl			;5067
	ld hl,05482h		;5068   ; los de los destellos
	add a,l			;506b
	ld l,a			;506c
	ld a,h			;506d
	adc a,000h		;506e
	ld h,a			;5070
	ld a,(hl)			;5071
	pop hl			;5072
	or b			;5073
	ld (hl),a			;5074
	inc hl			;5075
	jp el_otro_disparo		;5076
esconde_el_disparo:
	ld a,0c0h		;5079   ; fuera de la pantalla
	ld (hl),a			;507b
	inc hl			;507c
	inc hl			;507d
	inc hl			;507e
	inc hl			;507f
el_otro_disparo:
	ld de,00010h		;5080   ; dieciseis bytes cada uno
	add ix,de		;5083   ; la siguiente
	ex af,af'			;5085   ; lo guarda en los de repuesto
	dec a			;5086
	jp nz,mueve_un_disparo		;5087
	ret			;508a

; ----------------------------------------------------------------------
; DATOS sin_uso: Dieciseis bytes que nadie lee
;   0x508b..0x509b  (16 bytes)
DATA_sin_uso:
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,010h,010h	; 508b  ................

; ======================================================================
; CODIGO 0x509b..0x528e  (499 bytes)
; ======================================================================


sube_un_punto:
	ld a,(ix+006h)		;509b   ; su linea
	sub 001h		;509e
	ld (ix+006h),a		;50a0   ; su linea
	ret nc			;50a3
	ld (ix+004h),0ffh		;50a4   ; se ha salido
	ret			;50a8
baja_un_punto:
	ld a,(ix+006h)		;50a9   ; su linea
	add a,001h		;50ac
	cp 0b0h		;50ae   ; el suelo
	ld (ix+006h),a		;50b0   ; su linea
	ret c			;50b3
	ld (ix+004h),0ffh		;50b4   ; se ha salido
	ret			;50b8
un_punto_a_la_izquierda:
	ld a,(ix+005h)		;50b9   ; su columna
	sub 001h		;50bc
	ld (ix+005h),a		;50be   ; su columna
	ret nc			;50c1
	ld (ix+004h),0ffh		;50c2   ; se ha salido
	ret			;50c6
un_punto_a_la_derecha:
	ld a,(ix+005h)		;50c7   ; su columna
	add a,001h		;50ca
	ld (ix+005h),a		;50cc   ; su columna
	ret nc			;50cf
	ld (ix+004h),0ffh		;50d0   ; se ha salido
	ret			;50d4
mueve_los_pedazos:
	di			;50d5
	ld a,010h		;50d6   ; los dieciseis
	ld ix,0c477h		;50d8   ; los dieciseis trozos del que estalla
	ld hl,(0c2a4h)		;50dc   ; donde va el sprite siguiente
mueve_un_pedazo:
	ex af,af'			;50df   ; y lo recupera
	ld a,(ix+004h)		;50e0   ; hacia donde va; FFh, ninguno
	and 0f0h		;50e3
	jp nz,haz_tiempo_4		;50e5   ; se ha salido
	ld c,000h		;50e8
	ld a,(ix+002h)		;50ea   ; la fraccion a lo ancho
	add a,(ix+000h)		;50ed   ; lo que avanza a lo ancho
	ld (ix+002h),a		;50f0   ; la fraccion a lo ancho
	jp p,pedazo_a_lo_alto		;50f3   ; aun no cambia de punto
	inc c			;50f6
	and 07fh		;50f7
	ld (ix+002h),a		;50f9   ; la fraccion a lo ancho
	ld a,(ix+004h)		;50fc   ; hacia donde va; FFh, ninguno
	cp 008h		;50ff   ; hacia que lado
	jr nc,pedazo_a_la_izquierda		;5101
	call un_punto_a_la_derecha		;5103
	jr pedazo_a_lo_alto		;5106
pedazo_a_la_izquierda:
	call un_punto_a_la_izquierda		;5108
pedazo_a_lo_alto:
	ld a,(ix+003h)		;510b   ; la fraccion a lo alto
	add a,(ix+001h)		;510e   ; lo que avanza a lo alto
	ld (ix+003h),a		;5111   ; la fraccion a lo alto
	jp p,pinta_el_pedazo		;5114   ; aun no cambia de punto
	and 07fh		;5117
	ld (ix+003h),a		;5119   ; la fraccion a lo alto
	inc c			;511c
	ld a,(ix+004h)		;511d   ; hacia donde va; FFh, ninguno
	add a,004h		;5120   ; un cuarto de vuelta
	and 00fh		;5122
	cp 008h		;5124   ; hacia arriba o hacia abajo
	jr nc,pedazo_hacia_abajo		;5126
	call sube_un_punto		;5128
	jr pinta_el_pedazo		;512b
pedazo_hacia_abajo:
	call baja_un_punto		;512d
pinta_el_pedazo:
	ld a,(ix+004h)		;5130   ; hacia donde va; FFh, ninguno
	and 0f0h		;5133
	jr nz,haz_tiempo_4		;5135
	ld a,(ix+006h)		;5137   ; su linea
	add a,017h		;513a   ; su margen
	ld (hl),a			;513c
	inc hl			;513d
	ld a,(ix+005h)		;513e   ; su columna
	ld b,000h		;5141
	sub 008h		;5143   ; lo mismo
	jr nc,su_dibujo_2		;5145
	ld b,080h		;5147   ; por la izquierda de la pantalla
	add a,020h		;5149
su_dibujo_2:
	ld (hl),a			;514b
	inc hl			;514c
	push bc			;514d
	ld b,0f0h		;514e   ; si era una bola, otra bola
	ld a,(0c3ceh)		;5150   ; si el que estalla es una bola
	and a			;5153   ; es un robot
	jr nz,su_color_3		;5154
	ld a,r		;5156   ; si no, un trozo cualquiera
	and 07ch		;5158   ; de los treinta y dos
	ld b,a			;515a
su_color_3:
	ld (hl),b			;515b
	pop bc			;515c
	inc hl			;515d
	ld a,(ix+007h)		;515e   ; la cuenta del color
	inc a			;5161
	and 007h		;5162   ; ocho colores que se turnan
	ld (ix+007h),a		;5164   ; la cuenta del color
	push hl			;5167
	ld hl,05482h		;5168
	add a,l			;516b
	ld l,a			;516c
	ld a,h			;516d
	adc a,000h		;516e
	ld h,a			;5170
	ld a,(hl)			;5171
	pop hl			;5172
	or b			;5173
	ld (hl),a			;5174
	inc hl			;5175
	jp el_pedazo_siguiente		;5176
haz_tiempo_4:
	push hl			;5179
	ld hl,00004h		;517a   ; para que dure lo mismo
	call espera		;517d   ; hl, cuanto
	pop hl			;5180
el_pedazo_siguiente:
	ld de,00010h		;5181
	add ix,de		;5184   ; la siguiente
	ex af,af'			;5186   ; lo guarda en los de repuesto
	dec a			;5187
	jp nz,mueve_un_pedazo		;5188
	ld (0c2a4h),hl		;518b   ; donde va el sprite siguiente
	call manda_los_sprites_2		;518e   ; los manda
	ei			;5191
	ret			;5192
sin_disparos:
	ld hl,0c3cfh		;5193   ; el disparo del azul
	ld de,0c3d0h		;5196   ; el disparo del azul
	ld bc,0001fh		;5199   ; las dos fichas
	ld (hl),0ffh		;519c   ; el disparo del azul
	ldir		;519e   ; 31 bytes
	ret			;51a0
mira_los_disparos:
	push bc			;51a1
	push de			;51a2
	push hl			;51a3
	ld iy,0c3cfh		;51a4   ; el disparo del azul
	ld ix,0c5a5h		;51a8   ; el del azul da al rojo
	ld b,002h		;51ac   ; y luego, al reves
mira_un_disparo:
	ld a,(iy+004h)		;51ae   ; hacia donde va; FFh, ninguno
	inc a			;51b1
	jp z,el_otro		;51b2   ; no vuela
	ld d,(iy+005h)		;51b5   ; su columna
	ld a,(iy+006h)		;51b8   ; su linea
	sub 010h		;51bb   ; la punta
	ld e,a			;51bd
	call que_hay_ahi		;51be   ; que hay ahi
	ld a,(0ec49h)		;51c1   ; desde que caracter paran los disparos
	dec a			;51c4
	cp (hl)			;51c5   ; desde ahi, paran los disparos
	jp nc,le_da_al_otro		;51c6   ; no lo para nada
	ld a,(0ec4ah)		;51c9   ; desde que caracter se rompe con los disparos
	dec a			;51cc
	cp (hl)			;51cd   ; desde ahi, se rompen
	jp nc,estalla_el_disparo		;51ce   ; no se rompe
	push bc			;51d1
	ld c,000h		;51d2
	ld a,(hl)			;51d4
	and 003h		;51d5   ; entero
	jr nz,o_quitalo		;51d7
	ld a,(iy+004h)		;51d9   ; hacia donde va; FFh, ninguno
	add a,002h		;51dc   ; segun por donde le haya dado
	and 00fh		;51de
	inc c			;51e0
	cp 005h		;51e1   ; por un lado
	jr c,rompelo		;51e3
	inc c			;51e5
	cp 00ah		;51e6   ; por otro
	jr c,rompelo		;51e8
	inc c			;51ea
rompelo:
	ld a,(hl)			;51eb
	and 0fch		;51ec
	or c			;51ee   ; una de las tres mellas
	ld c,a			;51ef
o_quitalo:
	ld a,c			;51f0
	call cambia_una_casilla		;51f1   ; en la pantalla
	pop bc			;51f4
	jp estalla_el_disparo		;51f5
le_da_al_otro:
	ld a,(ix+000h)		;51f8   ; su columna
	add a,(ix+010h)		;51fb   ; su cuerpo
	ld d,a			;51fe
	ld a,(ix+001h)		;51ff   ; su linea
	add a,(ix+011h)		;5202   ; donde empieza su cuerpo, a lo alto
	add a,010h		;5205   ; lo mismo, a lo alto
	ld e,a			;5207
	ld a,(iy+005h)		;5208   ; su columna
	sub d			;520b
	jr c,el_otro		;520c
	ld d,a			;520e
	ld a,(iy+006h)		;520f   ; su linea
	sub e			;5212
	jr c,el_otro		;5213
	ld e,a			;5215
	ld a,(ix+012h)		;5216   ; el ancho de su cuerpo
	cp d			;5219   ; mas alla del ancho
	jr c,el_otro		;521a
	ld a,(ix+013h)		;521c   ; el alto de su cuerpo
	cp e			;521f   ; o del alto
	jr c,el_otro		;5220
	ld a,(iy+004h)		;5222   ; hacia donde va; FFh, ninguno
	call empujon		;5225   ; hacia donde sale despedido
	ld (ix+005h),d		;5228   ; lo que le queda de empujon
	ld (ix+003h),e		;522b   ; el salto: FFh, en el suelo
	push bc			;522e
	ld a,b			;522f
	inc a			;5230   ; el otro
	and 001h		;5231
	ld c,(ix+014h)		;5233   ; lo que le quita un rayo
	call quita_energia		;5236   ; le quita energia
	xor 001h		;5239
	ld bc,00003h		;523b   ; treinta puntos
	call suma_puntos		;523e   ; al que ha tirado
	pop bc			;5241
estalla_el_disparo:
	push bc			;5242
	ld (iy+004h),0ffh		;5243   ; ya no vuela
	ld bc,00f08h		;5247   ; blanco y rojo
	ld a,(iy+005h)		;524a   ; su columna
	sub 008h		;524d
	cp 0f8h		;524f
	jr c,pinta_el_destello		;5251
	set 7,b		;5253   ; por la izquierda de la pantalla
	set 7,c		;5255
	add a,010h		;5257
pinta_el_destello:
	ld d,a			;5259
	ld a,(iy+006h)		;525a   ; su linea
	add a,007h		;525d
	ld e,a			;525f
	call un_destello		;5260   ; un destello
	pop bc			;5263
	push hl			;5264
	ld hl,06856h		;5265   ; el sonido
	call efecto		;5268   ; hl, cual
	pop hl			;526b
el_otro:
	ld de,0ffe0h		;526c   ; el otro robot
	add ix,de		;526f   ; la siguiente
	ld de,00010h		;5271   ; y el otro disparo
	add iy,de		;5274
	dec b			;5276
	jp nz,mira_un_disparo		;5277
	pop hl			;527a
	pop de			;527b
	pop bc			;527c
	ret			;527d
empujon:		; a, por donde le ha dado; sale en d y e
	push hl			;527e
	push bc			;527f
	ld hl,0528eh		;5280   ; dieciseis direcciones
	ld b,000h		;5283
	add a,a			;5285   ; por 2
	ld c,a			;5286
	add hl,bc			;5287
	ld d,(hl)			;5288
	inc hl			;5289
	ld e,(hl)			;528a
	pop bc			;528b
	pop hl			;528c
	ret			;528d

; ----------------------------------------------------------------------
; DATOS empujones: Dieciseis direcciones: lo que salta el que recibe
;   0x528e..0x52ae  (32 bytes)
DATA_empujones:
	defb 000h,010h,004h,00eh,005h,00ch,006h,00ah,007h,084h,006h,086h,005h,088h,004h,08ah	; 528e  ................
	defb 000h,08ch,014h,08ah,015h,088h,016h,086h,017h,084h,016h,00ah,015h,00ch,014h,00eh	; 529e  ................

; ======================================================================
; CODIGO 0x52ae..0x5482  (468 bytes)
; ======================================================================


que_hay_ahi:		; d y e, columna y linea; sale en hl
	push de			;52ae
	ld a,e			;52af
	add a,020h		;52b0   ; las cuatro filas del marcador
	ld l,a			;52b2
	ld h,000h		;52b3
	add hl,hl			;52b5   ; por 4
	add hl,hl			;52b6
	srl d		;52b7   ; entre ocho
	srl d		;52b9
	srl d		;52bb
	ld a,l			;52bd
	and 0e0h		;52be
	or d			;52c0
	ld l,a			;52c1
	ld de,0e8d8h		;52c2   ; en la copia de la pantalla
	add hl,de			;52c5
	pop de			;52c6
	ret			;52c7
cinco_cifras:		; hl, el numero; de, donde
	ld bc,02710h		;52c8   ; de diez mil en diez mil
	call saca_una_cifra		;52cb
cuatro_cifras:
	ld bc,003e8h		;52ce   ; de mil en mil
	ld a,000h		;52d1
	call saca_una_cifra		;52d3
tres_cifras:
	ld bc,00064h		;52d6   ; de cien en cien
	ld a,000h		;52d9
	call saca_una_cifra		;52db
dos_cifras:
	ld bc,0000ah		;52de   ; de diez en diez
	ld a,000h		;52e1
	call saca_una_cifra		;52e3
una_cifra:
	ld a,l			;52e6
	call escribe_la_cifra		;52e7
	ex de,hl			;52ea
	ret			;52eb
saca_una_cifra:
	dec a			;52ec
	and a			;52ed
resta:
	inc a			;52ee
	sbc hl,bc		;52ef
	jp nc,resta		;52f1
	add hl,bc			;52f4
escribe_la_cifra:
	add a,020h		;52f5   ; la primera es el 20h
	ex de,hl			;52f7
	call escribe_el_video		;52f8
	inc hl			;52fb
	ex de,hl			;52fc
	ret			;52fd
suma_puntos:		; a, a quien; bc, de diez en diez
	push bc			;52fe
	push de			;52ff
	push hl			;5300
	push ix		;5301
	ld de,01821h		;5303
	ld ix,0c101h		;5306   ; los puntos del azul, de diez en diez
	ld hl,0c58ch		;530a   ; el azul: 80h, lo lleva el ordenador; 4, ha caido
	and a			;530d
	jr z,si_es_una_persona		;530e
	ld de,01839h		;5310
	ld ix,0c104h		;5313   ; los puntos del rojo, de diez en diez
	ld hl,0c5ach		;5317   ; el rojo
si_es_una_persona:
	bit 7,(hl)		;531a   ; el rojo: 80h, lo lleva el ordenador; 4, ha caido
	jr nz,sumados		;531c   ; el ordenador no suma
	ld h,(ix+001h)		;531e   ; los puntos, byte alto
	ld l,(ix+000h)		;5321   ; los puntos, byte bajo
	add hl,bc			;5324
	ld (ix+001h),h		;5325   ; los puntos, byte alto
	ld (ix+000h),l		;5328   ; los puntos, byte bajo
	ld bc,0c350h		;532b   ; mas de 50000
	and a			;532e
	sbc hl,bc		;532f
	jr c,escribelos		;5331
	ld (ix+001h),h		;5333   ; los puntos, byte alto
	ld (ix+000h),l		;5336   ; los puntos, byte bajo
	inc (ix+002h)		;5339   ; lo que pasa de 50000
escribelos:
	ld h,(ix+001h)		;533c   ; los puntos, byte alto
	ld l,(ix+000h)		;533f   ; los puntos, byte bajo
	ld a,000h		;5342
	bit 0,(ix+002h)		;5344   ; lo que pasa de 50000
	jr z,a_la_pantalla		;5348
	ld a,005h		;534a   ; con las cincuenta mil que se llevan
a_la_pantalla:
	call cinco_cifras		;534c   ; hl, el numero; de, donde
sumados:
	pop ix		;534f
	pop hl			;5351
	pop de			;5352
	pop bc			;5353
	ret			;5354
quita_energia:		; a, a quien; c, cuanto
	push af			;5355
	push bc			;5356
	push de			;5357
	push hl			;5358
	push ix		;5359
	and a			;535b
	jr nz,energia_del_rojo		;535c
	ld ix,0c585h		;535e   ; el azul: la columna
	ld a,(ix+006h)		;5362   ; su energia
	sub c			;5365   ; lo que le quede
	jr nc,escribe_la_del_azul		;5366
	set 2,(ix+007h)		;5368   ; nada: ha caido
	xor a			;536c
	ld (ix+004h),a		;536d   ; la cuenta de los pasos
escribe_la_del_azul:
	ld (ix+006h),a		;5370   ; su energia
	ld l,a			;5373
	ld h,000h		;5374
	ld de,01843h		;5376
	call tres_cifras		;5379
	jp energia_escrita		;537c
energia_del_rojo:
	ld ix,0c5a5h		;537f   ; el rojo: la columna
	ld a,(ix+006h)		;5383   ; su energia
	sub c			;5386   ; lo que le quede
	jr nc,escribe_la_del_rojo		;5387
	inc hl			;5389
	set 2,(ix+007h)		;538a   ; nada: ha caido
	xor a			;538e
	ld (ix+004h),a		;538f   ; la cuenta de los pasos
escribe_la_del_rojo:
	ld (ix+006h),a		;5392   ; su energia
	ld l,a			;5395
	ld h,000h		;5396
	ld de,0185bh		;5398
	call tres_cifras		;539b
energia_escrita:
	pop ix		;539e
	pop hl			;53a0
	pop de			;53a1
	pop bc			;53a2
	pop af			;53a3   ; quien, otra vez
	ret			;53a4
estalla:		; a, quien
	push bc			;53a5
	push de			;53a6
	push hl			;53a7
	push af			;53a8
	ld a,0c0h		;53a9   ; los disparos, fuera
	ld (0c134h),a		;53ab   ; los sprites de los disparos
	ld (0c138h),a		;53ae   ; los sprites de los disparos
	ld hl,0c13ch		;53b1   ; los sprites, conforme se preparan
	ld (0c2a4h),hl		;53b4   ; donde va el sprite siguiente
	call dibuja_los_robots		;53b7   ; los dos robots
	pop af			;53ba
	ld hl,(0c585h)		;53bb   ; el azul: la columna
	ld de,(0c5a5h)		;53be   ; el rojo: la columna
	ld ix,0c5a5h		;53c2   ; el rojo: la columna
	and a			;53c6
	jr nz,estalla_ese		;53c7
	ex de,hl			;53c9
	ld ix,0c585h		;53ca   ; el azul: la columna
estalla_ese:
	ld a,(ix+019h)		;53ce   ; si es una bola
	ld (0c3ceh),a		;53d1   ; si el que estalla es una bola
	ld a,d			;53d4
	add a,020h		;53d5   ; el centro
	ld d,e			;53d7
	ld e,a			;53d8
	push de			;53d9
	ld hl,(0c2a4h)		;53da   ; donde va el sprite siguiente
	ld b,040h		;53dd   ; sesenta y cuatro destellos
un_destello_al_azar:
	push bc			;53df
	push de			;53e0
	push hl			;53e1
	ld c,000h		;53e2
	call al_azar		;53e4   ; a lo ancho
	and 00fh		;53e7
	sub 008h		;53e9   ; ocho puntos a cada lado
	add a,d			;53eb
	sub 00ch		;53ec
	cp 0f8h		;53ee   ; por la izquierda de la pantalla
	jr c,a_lo_alto_2		;53f0
	ld c,080h		;53f2   ; con su marca
	add a,010h		;53f4
a_lo_alto_2:
	ld d,a			;53f6
	call al_azar		;53f7   ; a lo alto
	and 00fh		;53fa
	sub 008h		;53fc
	add a,e			;53fe
	sub 008h		;53ff
	ld e,a			;5401
	xor a			;5402
	ld (0c2a8h),a		;5403   ; cuantos destellos van en este cuadro
	ld (0c2a4h),hl		;5406   ; donde va el sprite siguiente
	push de			;5409
	ld de,05482h		;540a   ; un azar de 0 a 21633
	call al_azar		;540d   ; un color
	and 007h		;5410
	ld l,a			;5412
	ld h,000h		;5413
	add hl,de			;5415
	ld a,(hl)			;5416
	or c			;5417
	ld b,a			;5418
	call al_azar		;5419   ; y otro
	and 007h		;541c
	ld l,a			;541e
	ld h,000h		;541f
	add hl,de			;5421
	ld a,(hl)			;5422
	or c			;5423
	ld c,a			;5424
	pop de			;5425
	call un_destello		;5426   ; lo pinta
	ld hl,0687eh		;5429   ; el sonido
	call efecto		;542c   ; hl, cual
	ld hl,00300h		;542f   ; una espera
	call espera		;5432   ; hl, cuanto
	pop hl			;5435
	pop de			;5436
	pop bc			;5437
	djnz un_destello_al_azar		;5438
	ld hl,068f0h		;543a   ; corta el sonido
	call efecto		;543d   ; hl, cual
	pop hl			;5440
	push ix		;5441
	call salta_en_pedazos		;5443   ; los pedazos
	pop ix		;5446
	ld (ix+001h),0b1h		;5448   ; y el robot, fuera
	ld hl,06892h		;544c   ; el otro sonido
	call efecto		;544f   ; hl, cual
	ld hl,0c13ch		;5452   ; los sprites, conforme se preparan
	ld (0c2a4h),hl		;5455   ; donde va el sprite siguiente
	call dibuja_los_robots		;5458
	ld hl,(0c2a4h)		;545b   ; donde va el sprite siguiente
mientras_vuelen:
	push hl			;545e
	ld (0c2a4h),hl		;545f   ; donde va el sprite siguiente
	call mueve_los_pedazos		;5462
	ld b,010h		;5465   ; los dieciseis
	ld c,000h		;5467
	ld de,00010h		;5469
	ld hl,0c47bh		;546c   ; los dieciseis trozos del que estalla
cuenta_los_que_se_han_ido:
	ld a,(hl)			;546f   ; los dieciseis trozos del que estalla
	and 0f0h		;5470
	jr z,otro_pedazo		;5472
	inc c			;5474
otro_pedazo:
	add hl,de			;5475
	djnz cuenta_los_que_se_han_ido		;5476
	pop hl			;5478
	ld a,c			;5479
	cp 010h		;547a   ; todos fuera
	jr nz,mientras_vuelen		;547c
	pop hl			;547e
	pop de			;547f
	pop bc			;5480
	ret			;5481

; ----------------------------------------------------------------------
; DATOS colores_de_los_destellos: Ocho
;   0x5482..0x548a  (8 bytes)
DATA_colores_de_los_destellos:
	defb 003h,007h,002h,009h,00bh,00eh,00dh,00fh	; 5482  ........

; ======================================================================
; CODIGO 0x548a..0x56fd  (627 bytes)
; ======================================================================


cambia_una_casilla:		; hl, cual; a, por que
	push de			;548a
	push hl			;548b
	ld (hl),a			;548c
	ld de,02f28h		;548d   ; de la copia a la pantalla
	add hl,de			;5490
	call escribe_el_video		;5491
	pop hl			;5494
	pop de			;5495
	ret			;5496

; ----------------------------------------------------------------------
; ===== LOS ROBOTS =====
; ----------------------------------------------------------------------
apunta_al_otro:		; el fusil se mueve solo: siempre hacia el contrario
	ld ix,0c585h		;5497   ; el azul: la columna
	ld de,(0c585h)		;549b   ; el azul: la columna
	ld hl,(0c5a5h)		;549f   ; el rojo: la columna
	ld b,002h		;54a2   ; los dos
apunta_uno:
	push bc			;54a4
	push de			;54a5
	push hl			;54a6
	bit 2,(ix+007h)		;54a7   ; como esta: 80h, lo lleva el ordenador; 8, agachado; 4, ha caido
	jp nz,apunta_el_otro		;54ab   ; ha caido
	ld a,l			;54ae
	ld l,000h		;54af
	sub e			;54b1   ; a que distancia, a lo ancho
	jr nc,a_que_altura		;54b2
	neg		;54b4   ; por el otro lado
	ld l,002h		;54b6   ; esta a la izquierda
a_que_altura:
	ld b,a			;54b8
	ld a,d			;54b9
	sub h			;54ba   ; a que distancia, a lo alto
	jr nc,cual_es_mayor		;54bb
	inc l			;54bd
	neg		;54be   ; por el otro lado
cual_es_mayor:
	ld c,a			;54c0
	push bc			;54c1
	ld a,l			;54c2
	and 003h		;54c3
	ld l,a			;54c5
	rra			;54c6   ; entre 2
	and 001h		;54c7
	xor l			;54c9
	add a,a			;54ca   ; por 2
	ex af,af'			;54cb   ; lo guarda en los de repuesto
	pop bc			;54cc
	ld d,001h		;54cd   ; mas ancho que alto
	ld a,c			;54cf
	cp b			;54d0
	jr c,en_que_octavo		;54d1
	ld c,b			;54d3
	ld b,a			;54d4
	ld d,000h		;54d5   ; mas alto que ancho
en_que_octavo:
	ex af,af'			;54d7   ; y lo recupera
	ld e,a			;54d8
	rra			;54d9   ; entre 2
	and 001h		;54da
	xor d			;54dc
	or e			;54dd
	add a,a			;54de   ; por 2
	ex af,af'			;54df   ; y lo recupera
	ld d,c			;54e0
	ld e,000h		;54e1
	ld c,000h		;54e3
	call divide		;54e5   ; uno entre el otro
	ld l,a			;54e8
	ld h,b			;54e9
	ex af,af'			;54ea   ; y lo recupera
	ld d,a			;54eb
	ld a,000h		;54ec
	ld bc,00506h		;54ee   ; casi recto
	and a			;54f1
	sbc hl,bc		;54f2
	jr nc,un_poco_mas_o_menos		;54f4
	add hl,bc			;54f6
	inc a			;54f7
	ld bc,0017fh		;54f8   ; en diagonal
	and a			;54fb
	sbc hl,bc		;54fc
	jr nc,un_poco_mas_o_menos		;54fe
	inc a			;5500
un_poco_mas_o_menos:
	ld e,001h		;5501   ; hacia un lado
	bit 1,d		;5503
	jr z,corrige_la_direccion		;5505
	neg		;5507   ; cambia de signo
	ld e,0ffh		;5509   ; o hacia el otro
	inc d			;550b
	inc d			;550c
corrige_la_direccion:
	add a,d			;550d
	cp 008h		;550e   ; justo hacia abajo
	jr nz,hacia_que_lado_mira		;5510
	ld d,a			;5512
	ld a,(ix+019h)		;5513   ; si es una bola
	and a			;5516
	ld a,d			;5517
	jr nz,hacia_que_lado_mira		;5518
	add a,e			;551a   ; las bolas no apuntan al suelo
hacia_que_lado_mira:
	ld d,a			;551b
	add a,a			;551c   ; por 2
	and 010h		;551d   ; de un lado o de otro
	or d			;551f
	and a			;5520
	jr nz,guarda_la_direccion		;5521
	ld a,(ix+002h)		;5523   ; a donde apunta; los bits 6 y 7, si anda
	and 010h		;5526   ; si esta encima, como estaba
	or d			;5528
guarda_la_direccion:
	ld d,a			;5529
	ld a,(ix+002h)		;552a   ; a donde apunta; los bits 6 y 7, si anda
	and 0e0h		;552d   ; lo demas, igual
	or d			;552f
	ld (ix+002h),a		;5530   ; a donde apunta; los bits 6 y 7, si anda
apunta_el_otro:
	pop de			;5533
	pop hl			;5534
	pop bc			;5535
	dec b			;5536
	ret z			;5537   ; ya estan los dos
	ld a,b			;5538
	ld bc,00020h		;5539   ; 32 bytes
	add ix,bc		;553c
	ld b,a			;553e
	jp apunta_uno		;553f
mueve_un_robot:		; a, cual
	push bc			;5542
	push hl			;5543
	ld ix,0c585h		;5544   ; el azul: la columna
	ld iy,0c3dfh		;5548   ; el disparo del otro
	and a			;554c
	jr z,quien_lo_lleva		;554d
	ld ix,0c5a5h		;554f   ; el rojo: la columna
	ld iy,0c3cfh		;5553   ; lo mismo
quien_lo_lleva:
	bit 7,(ix+007h)		;5557   ; como esta: 80h, lo lleva el ordenador; 8, agachado; 4, ha caido
	jr nz,lo_lleva_el_ordenador		;555b
	res 3,(ix+007h)		;555d   ; como esta: 80h, lo lleva el ordenador; 8, agachado; 4, ha caido
	call lee_la_palanca		;5561   ; la palanca
	jp que_quiere_hacer		;5564
lo_lleva_el_ordenador:
	call piensa		;5567   ; lo que se le ocurra
que_quiere_hacer:
	ld hl,056fdh		;556a   ; en cuatro bits
	ld c,a			;556d
	ld b,000h		;556e   ; si ha caido, nada
	add hl,bc			;5570
	ld b,(hl)			;5571
	res 5,(ix+002h)		;5572   ; a donde apunta; los bits 6 y 7, si anda
	bit 2,(ix+007h)		;5576   ; como esta: 80h, lo lleva el ordenador; 8, agachado; 4, ha caido
	jr z,mira_como_esta		;557a
	ld b,000h		;557c
mira_como_esta:
	ld d,(ix+000h)		;557e   ; su columna
	ld e,(ix+001h)		;5581   ; su linea
	ld a,(ix+005h)		;5584   ; lo que le queda de empujon
	and a			;5587
	jr nz,sale_despedido		;5588   ; sale despedido
	ld a,(ix+007h)		;558a   ; como esta: 80h, lo lleva el ordenador; 8, agachado; 4, ha caido
	and 033h		;558d   ; acaba de caer o de dar una patada
	jr z,anda		;558f
	ld b,001h		;5591   ; lo que le queda
	cp 010h		;5593   ; la patada
	jr c,espera_a_que_se_recupere		;5595
	ld b,011h		;5597   ; las dos cosas
	and 003h		;5599
	jr nz,espera_a_que_se_recupere		;559b
	dec b			;559d
espera_a_que_se_recupere:
	ld a,(ix+007h)		;559e   ; como esta: 80h, lo lleva el ordenador; 8, agachado; 4, ha caido
	sub b			;55a1
	ld (ix+007h),a		;55a2   ; como esta: 80h, lo lleva el ordenador; 8, agachado; 4, ha caido
	jp mira_las_paredes		;55a5
anda:
	bit 0,b		;55a8   ; a la derecha
	jr nz,a_la_derecha		;55aa
	bit 1,b		;55ac   ; a la izquierda
	jr nz,a_la_izquierda_2		;55ae
	ld a,(ix+002h)		;55b0   ; a donde apunta; los bits 6 y 7, si anda
	and 0c0h		;55b3   ; ya andaba
	cp 040h		;55b5   ; a la derecha
	jr nz,sigue_a_la_izquierda		;55b7
a_la_derecha:
	ld a,d			;55b9
	add a,(ix+017h)		;55ba   ; lo que anda de un paso
	ld d,a			;55bd
	set 6,(ix+002h)		;55be   ; anda
	res 7,(ix+002h)		;55c2   ; a donde apunta; los bits 6 y 7, si anda
	res 3,(ix+007h)		;55c6   ; como esta: 80h, lo lleva el ordenador; 8, agachado; 4, ha caido
	jp salta		;55ca
sigue_a_la_izquierda:
	ld a,(ix+002h)		;55cd   ; a donde apunta; los bits 6 y 7, si anda
	and 0c0h		;55d0
	cp 0c0h		;55d2   ; iba hacia alli
	jr nz,salta		;55d4
a_la_izquierda_2:
	ld a,d			;55d6
	sub (ix+017h)		;55d7   ; lo que anda de un paso
	ld d,a			;55da
	set 6,(ix+002h)		;55db   ; a donde apunta; los bits 6 y 7, si anda
	set 7,(ix+002h)		;55df   ; y hacia ese lado
	res 3,(ix+007h)		;55e3   ; como esta: 80h, lo lleva el ordenador; 8, agachado; 4, ha caido
	jp salta		;55e7
sale_despedido:
	push bc			;55ea
	ld hl,057e5h		;55eb   ; lo que le empuja
	ld c,a			;55ee
	ld b,000h		;55ef
	add hl,bc			;55f1
	ld a,(hl)			;55f2
	push af			;55f3
	add a,d			;55f4
	ld d,a			;55f5
	pop af			;55f6
	ld c,040h		;55f7   ; hacia un lado
	and 080h		;55f9
	jr z,un_paso_despedido		;55fb
	ld c,0c0h		;55fd   ; o hacia el otro
un_paso_despedido:
	ld a,(ix+002h)		;55ff   ; a donde apunta; los bits 6 y 7, si anda
	and 03fh		;5602
	or c			;5604
	ld (ix+002h),a		;5605   ; a donde apunta; los bits 6 y 7, si anda
	pop bc			;5608
	dec (ix+005h)		;5609   ; lo que le queda de empujon
	dec hl			;560c
	ld a,(hl)			;560d
	and a			;560e
	jr nz,salta		;560f
	ld (ix+005h),000h		;5611   ; lo que le queda de empujon
	ld a,(ix+003h)		;5615   ; el salto: FFh, en el suelo
	inc a			;5618
	jr nz,salta		;5619
	res 6,(ix+002h)		;561b   ; ya no anda
	res 7,(ix+002h)		;561f   ; a donde apunta; los bits 6 y 7, si anda
salta:
	bit 3,b		;5623   ; arriba
	jr z,se_agacha		;5625
	ld a,(ix+003h)		;5627   ; el salto: FFh, en el suelo
	cp 0ffh		;562a
	jr nz,mira_las_paredes		;562c   ; ya esta en el aire
	ld a,(ix+018h)		;562e   ; lo que salta
	ld (ix+003h),a		;5631   ; el salto: FFh, en el suelo
	res 3,(ix+007h)		;5634   ; como esta: 80h, lo lleva el ordenador; 8, agachado; 4, ha caido
	jr mira_las_paredes		;5638
se_agacha:
	bit 2,b		;563a   ; abajo
	jr z,mira_las_paredes		;563c
	ld a,(ix+003h)		;563e   ; el salto: FFh, en el suelo
	cp 0ffh		;5641
	jr nz,corta_el_salto		;5643
	ld a,b			;5645
	and 003h		;5646   ; andando no se agacha
	jr nz,mira_las_paredes		;5648
	set 3,(ix+007h)		;564a   ; agachado
	ld a,(ix+005h)		;564e   ; lo que le queda de empujon
	and a			;5651
	jr nz,mira_las_paredes		;5652
	res 6,(ix+002h)		;5654   ; a donde apunta; los bits 6 y 7, si anda
	res 7,(ix+002h)		;5658   ; a donde apunta; los bits 6 y 7, si anda
	jp mira_las_paredes		;565c
corta_el_salto:
	and 080h		;565f
	jr nz,mira_las_paredes		;5661
	bit 7,(ix+007h)		;5663   ; como esta: 80h, lo lleva el ordenador; 8, agachado; 4, ha caido
	jr nz,mira_las_paredes		;5667
	ld (ix+003h),080h		;5669   ; empieza a caer
mira_las_paredes:
	bit 6,(ix+002h)		;566d   ; a donde apunta; los bits 6 y 7, si anda
	jp z,cuenta_el_paso		;5671
	ld a,e			;5674
	cp 010h		;5675   ; por encima de la pantalla no hay
	jr c,mira_los_bordes		;5677
	push de			;5679
	add a,(ix+011h)		;567a   ; donde empieza su cuerpo, a lo alto
	ld e,a			;567d
	ld a,d			;567e
	add a,(ix+010h)		;567f   ; donde empieza su cuerpo, a lo ancho
	bit 7,(ix+002h)		;5682   ; a donde apunta; los bits 6 y 7, si anda
	jr nz,mira_esa_columna		;5686
	add a,(ix+012h)		;5688   ; el ancho de su cuerpo
mira_esa_columna:
	ld d,a			;568b
	call que_hay_ahi		;568c   ; que hay ahi
	pop de			;568f
	push hl			;5690
	pop iy		;5691
	ld a,(0ec49h)		;5693   ; desde que caracter paran los disparos
	dec a			;5696
	cp (iy+000h)		;5697   ; a la altura de la cabeza
	jr c,no_puede_pasar		;569a
	cp (iy+020h)		;569c   ; la de debajo
	jr c,no_puede_pasar		;569f
	bit 2,(ix+007h)		;56a1   ; como esta: 80h, lo lleva el ordenador; 8, agachado; 4, ha caido
	jr nz,mira_los_bordes		;56a5   ; una bola pasa por debajo
	inc (ix+019h)		;56a7   ; si es una bola
	dec (ix+019h)		;56aa   ; si es una bola
	jr nz,mira_los_bordes		;56ad
	cp (iy+040h)		;56af   ; la del pecho
	jr c,no_puede_pasar		;56b2
	inc (ix+005h)		;56b4   ; lo que le queda de empujon
	dec (ix+005h)		;56b7   ; lo que le queda de empujon
	jr nz,mira_los_pies		;56ba
	bit 3,(ix+007h)		;56bc   ; como esta: 80h, lo lleva el ordenador; 8, agachado; 4, ha caido
	jr nz,mira_los_bordes		;56c0
mira_los_pies:
	cp (iy+060h)		;56c2   ; la de los pies
	jr c,no_puede_pasar		;56c5
mira_los_bordes:
	ld a,d			;56c7
	sub 00eh		;56c8   ; el borde de la izquierda
	cp 0e4h		;56ca   ; y el de la derecha
	jr nc,no_puede_pasar		;56cc
	add a,00eh		;56ce
	ld (ix+000h),a		;56d0   ; su columna
	jp cuenta_el_paso		;56d3
no_puede_pasar:
	bit 3,(ix+007h)		;56d6   ; como esta: 80h, lo lleva el ordenador; 8, agachado; 4, ha caido
	jr nz,cuenta_el_paso		;56da
	dec (ix+000h)		;56dc   ; se aparta un punto
	bit 7,(ix+002h)		;56df   ; a donde apunta; los bits 6 y 7, si anda
	jp z,se_para		;56e3
	inc (ix+000h)		;56e6   ; hacia el otro lado
	inc (ix+000h)		;56e9   ; su columna
se_para:
	set 5,(ix+002h)		;56ec   ; a donde apunta; los bits 6 y 7, si anda
	res 6,(ix+002h)		;56f0   ; a donde apunta; los bits 6 y 7, si anda
cuenta_el_paso:
	inc (ix+004h)		;56f4   ; la cuenta de los pasos
	call apunta_al_otro		;56f7   ; y vuelve a apuntar
	pop hl			;56fa
	pop de			;56fb
	ret			;56fc

; ----------------------------------------------------------------------
; DATOS de_palanca_a_bits: Las nueve posiciones
;   0x56fd..0x5706  (9 bytes)
DATA_de_palanca_a_bits:
	defb 000h,008h,009h,001h,005h,004h,006h,002h,00ah	; 56fd  .........

; ======================================================================
; CODIGO 0x5706..0x57c4  (190 bytes)
; ======================================================================


mueve_a_los_que_saltan:
	push bc			;5706
	push de			;5707
	push hl			;5708
	ld b,002h		;5709   ; los dos
	ld ix,0c585h		;570b   ; el azul: la columna
mueve_a_uno:
	ld a,(ix+003h)		;570f   ; el salto: FFh, en el suelo
	cp 0ffh		;5712   ; esta en el suelo
	jr nz,un_paso_del_salto		;5714
	call hay_suelo		;5716   ; tiene algo debajo
	jp c,mueve_al_otro		;5719
	ld (ix+003h),083h		;571c   ; no: empieza a caer
	jp mueve_al_otro		;5720
un_paso_del_salto:
	ld hl,057c4h		;5723   ; lo que se mueve
	ld c,a			;5726
	and 07fh		;5727
	ld e,a			;5729
	ld d,000h		;572a
	add hl,de			;572c
	ld a,(hl)			;572d
	bit 7,c		;572e
	jr nz,mueve_su_linea		;5730
	neg		;5732   ; al caer, hacia abajo
mueve_su_linea:
	add a,(ix+001h)		;5734   ; su linea
	ld (ix+001h),a		;5737   ; su linea
	bit 7,(ix+003h)		;573a   ; el salto: FFh, en el suelo
	jr nz,mira_el_suelo		;573e   ; esta cayendo
	cp 0e0h		;5740   ; por encima de la pantalla
	jr c,mira_el_techo		;5742
	ld (ix+001h),000h		;5744   ; su linea
	ld (ix+003h),080h		;5748   ; empieza a caer
	jr mueve_al_otro		;574c
mira_el_techo:
	add a,(ix+011h)		;574e   ; donde empieza su cuerpo, a lo alto
	ld e,a			;5751
	ld a,(ix+000h)		;5752   ; su columna
	add a,(ix+010h)		;5755   ; donde empieza su cuerpo, a lo ancho
	ld d,a			;5758
	call que_hay_ahi		;5759   ; que hay ahi
	ld a,(0ec49h)		;575c   ; desde que caracter paran los disparos
	dec a			;575f
	cp (hl)			;5760   ; una pared
	jr c,da_en_el_techo		;5761
	inc hl			;5763
	cp (hl)			;5764
	jr c,da_en_el_techo		;5765
	ld a,d			;5767
	add a,(ix+012h)		;5768   ; el ancho de su cuerpo
	ld d,a			;576b
	call que_hay_ahi		;576c   ; y al otro lado
	ld a,(0ec49h)		;576f   ; desde que caracter paran los disparos
	dec a			;5772
	cp (hl)			;5773
	jr nc,el_paso_siguiente		;5774
da_en_el_techo:
	ld (ix+003h),080h		;5776   ; el salto: FFh, en el suelo
	jr mueve_al_otro		;577a
mira_el_suelo:
	call hay_suelo		;577c   ; hay donde caer
	jr nc,el_paso_siguiente		;577f
	ld a,(ix+001h)		;5781   ; su linea
	sub 006h		;5784
	and 0f8h		;5786   ; justo encima
	add a,006h		;5788
	ld (ix+001h),a		;578a   ; su linea
	ld (ix+003h),0ffh		;578d   ; en el suelo
	res 6,(ix+002h)		;5791   ; a donde apunta; los bits 6 y 7, si anda
	res 7,(ix+002h)		;5795   ; a donde apunta; los bits 6 y 7, si anda
	set 1,(ix+007h)		;5799   ; se encoge un momento
	set 0,(ix+007h)		;579d   ; como esta: 80h, lo lleva el ordenador; 8, agachado; 4, ha caido
	jr mueve_al_otro		;57a1
el_paso_siguiente:
	inc c			;57a3
	jp m,ya_no_corre_mas		;57a4
	dec c			;57a7
	dec c			;57a8
	jr nz,guarda_el_paso		;57a9
	ld c,080h		;57ab   ; cae cada vez mas deprisa
	jr guarda_el_paso		;57ad
ya_no_corre_mas:
	inc hl			;57af
	inc (hl)			;57b0
	jr z,mueve_al_otro		;57b1
	dec (hl)			;57b3
guarda_el_paso:
	ld (ix+003h),c		;57b4   ; el salto: FFh, en el suelo
mueve_al_otro:
	ld de,00020h		;57b7   ; 32 bytes cada uno
	add ix,de		;57ba   ; la siguiente
	dec b			;57bc
	jp nz,mueve_a_uno		;57bd
	pop hl			;57c0
	pop de			;57c1
	pop bc			;57c2
	ret			;57c3

; ----------------------------------------------------------------------
; DATOS curva_del_salto: Lo que sube o baja en cada paso, y lo que empuja de
;   lado
;   0x57c4..0x5805  (65 bytes)
DATA_curva_del_salto:
	defb 000h,001h,002h,002h,003h,003h,004h,004h,005h,005h,006h,006h,006h,006h,006h,006h	; 57c4  ................
	defb 006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h	; 57d4  ................
	defb 0ffh,000h,002h,003h,004h,005h,006h,007h,007h,007h,007h,007h,007h,007h,007h,007h	; 57e4  ................
	defb 007h,000h,0feh,0fdh,0fch,0fbh,0fah,0f9h,0f9h,0f9h,0f9h,0f9h,0f9h,0f9h,0f9h,0f9h	; 57f4  ................
	defb 0f9h	; 5804

; ======================================================================
; CODIGO 0x5805..0x5c01  (1020 bytes)
; ======================================================================


pon_a_los_dos:
	ld ix,0c585h		;5805   ; el azul: la columna
	ld iy,0ec4bh		;5809   ; lo que diga la escena
	ld a,(iy+000h)		;580d   ; la columna del azul
	ld (ix+000h),a		;5810   ; su columna
	ld a,(iy+001h)		;5813   ; la linea del azul
	ld (ix+001h),a		;5816   ; su linea
	ld (ix+002h),000h		;5819   ; a donde apunta; los bits 6 y 7, si anda
	ld (ix+003h),0ffh		;581d   ; el salto: FFh, en el suelo
	ld (ix+004h),000h		;5821   ; la cuenta de los pasos
	ld (ix+005h),000h		;5825   ; lo que le queda de empujon
	ld a,(iy+003h)		;5829   ; su energia
	ld (ix+006h),a		;582c   ; su energia
	ld (ix+00eh),080h		;582f   ; aguanta un rato al caer
	ld a,(0c57dh)		;5833   ; el color del fusil del azul
	inc (iy+002h)		;5836   ; si se cambian los colores
	dec (iy+002h)		;5839   ; si se cambian los colores
	jr z,colores_del_azul		;583c
	rlca			;583e   ; el color de la escena, del reves
	rlca			;583f
	rlca			;5840
	rlca			;5841
colores_del_azul:
	ld (ix+009h),a		;5842   ; el color de su fusil
	ld (ix+007h),080h		;5845   ; lo lleva el ordenador
	ld a,(0c100h)		;5849   ; cuantas personas juegan: 0, ninguna; 1 o 2
	and a			;584c   ; no juega nadie
	jr z,y_el_rojo		;584d
	res 7,(ix+007h)		;584f   ; o una persona
y_el_rojo:
	ld a,(iy+008h)		;5853   ; la columna del rojo
	ld (ix+020h),a		;5856   ; el rojo: su columna
	ld a,(iy+009h)		;5859   ; la linea del rojo
	ld (ix+021h),a		;585c   ; el rojo: su linea
	ld (ix+022h),000h		;585f   ; el rojo: a donde apunta; los bits 6 y 7, si anda
	ld (ix+023h),0ffh		;5863   ; el rojo: el salto: FFh, en el suelo
	ld (ix+024h),000h		;5867   ; el rojo: la cuenta de los pasos
	ld (ix+025h),000h		;586b   ; el rojo: lo que le queda de empujon
	ld a,(iy+00bh)		;586f   ; su energia
	ld (ix+026h),a		;5872   ; el rojo: su energia
	ld (ix+02eh),080h		;5875   ; el rojo: lo que falta para acabar
	ld a,(0c584h)		;5879   ; el color del fusil del rojo
	inc (iy+00ah)		;587c   ; si se cambian sus colores
	dec (iy+00ah)		;587f   ; si se cambian sus colores
	jr z,colores_del_rojo		;5882
	rlca			;5884   ; el color de la escena, del reves
	rlca			;5885
	rlca			;5886
	rlca			;5887
colores_del_rojo:
	ld (ix+029h),a		;5888   ; el rojo: el color de su fusil
	ld (ix+027h),080h		;588b   ; lo lleva el ordenador
	ld a,(0c100h)		;588f   ; cuantas personas juegan: 0, ninguna; 1 o 2
	cp 002h		;5892   ; hacen falta dos personas
	jr c,puestos		;5894
	res 7,(ix+027h)		;5896   ; o la segunda
puestos:
	ret			;589a
mira_si_dispara:		; a, quien
	push bc			;589b
	push de			;589c
	push hl			;589d
	ld e,a			;589e
	and a			;589f
	jr nz,mira_el_boton_del_rojo		;58a0
	ld ix,0c585h		;58a2   ; el azul: la columna
	bit 7,(ix+007h)		;58a6   ; como esta: 80h, lo lleva el ordenador; 8, agachado; 4, ha caido
	jr z,boton_del_azul		;58aa
	jr aprieta		;58ac   ; el ordenador, siempre que pueda
boton_del_azul:
	ld a,000h		;58ae
	call boton		;58b0   ; la barra
	ld d,a			;58b3
	ld a,001h		;58b4
	call boton		;58b6   ; el primer boton
	or d			;58b9
	ld d,a			;58ba
	ld a,003h		;58bb
	call boton		;58bd   ; y el segundo
	or d			;58c0
	jp z,no_dispara		;58c1
	jr aprieta		;58c4
mira_el_boton_del_rojo:
	ld ix,0c5a5h		;58c6   ; el rojo: la columna
	bit 7,(ix+007h)		;58ca   ; como esta: 80h, lo lleva el ordenador; 8, agachado; 4, ha caido
	jr z,boton_del_rojo		;58ce
	jr aprieta		;58d0   ; el ordenador, siempre que pueda
boton_del_rojo:
	ld a,002h		;58d2
	call boton		;58d4   ; el de su palanca
	ld d,a			;58d7
	ld a,004h		;58d8
	call boton		;58da   ; y el segundo
	or d			;58dd
	jr nz,aprieta		;58de
	jp no_dispara		;58e0
aprieta:
	ld a,(ix+006h)		;58e3   ; su energia
	cp (ix+015h)		;58e6   ; no le llega la energia
	jr c,no_dispara		;58e9
	ld a,(ix+009h)		;58eb   ; el color de su fusil
	and 00fh		;58ee   ; tiene el fusil sin color
	jr z,no_dispara		;58f0
	ld a,(ix+00ah)		;58f2   ; la columna de la boca del fusil
	add a,008h		;58f5
	ld h,a			;58f7
	ld a,(ix+00bh)		;58f8   ; la linea de la boca del fusil
	add a,0f9h		;58fb   ; la punta
	ld l,a			;58fd
	ld c,(ix+00ch)		;58fe   ; el dibujo de su disparo
	ld a,(ix+015h)		;5901   ; lo que gasta al disparar
	dec a			;5904
	jr z,sale_el_rayo		;5905
	ld c,0a0h		;5907   ; un rayo mediano
	dec a			;5909
	jr z,sale_el_rayo		;590a
	ld c,0a4h		;590c   ; o uno gordo
sale_el_rayo:
	ld a,(ix+002h)		;590e   ; a donde apunta; los bits 6 y 7, si anda
	and 00fh		;5911
	ld b,a			;5913
	ld a,e			;5914
	call dispara		;5915   ; si puede
	jr nc,no_dispara		;5918
	ld a,e			;591a
	ld c,(ix+015h)		;591b   ; lo que gasta al disparar
	call quita_energia		;591e   ; le cuesta energia
	ld a,(ix+005h)		;5921   ; lo que le queda de empujon
	and a			;5924
	jr nz,no_dispara		;5925   ; ya salia despedido
	ld a,(ix+002h)		;5927   ; a donde apunta; los bits 6 y 7, si anda
	and 00fh		;592a
	jr z,no_dispara		;592c
	ld b,002h		;592e   ; el fusil le echa atras
	cp 008h		;5930   ; hacia un lado o hacia el otro
	jr nc,retroceso		;5932
	ld b,012h		;5934   ; lo mismo
retroceso:
	ld a,b			;5936
	ld b,(ix+003h)		;5937   ; el salto: FFh, en el suelo
	inc b			;593a
	jr z,apunta_el_retroceso		;593b
	add a,002h		;593d   ; en el aire, mas
apunta_el_retroceso:
	ld (ix+005h),a		;593f   ; lo que le queda de empujon
no_dispara:
	pop hl			;5942
	pop de			;5943
	pop bc			;5944
	ret			;5945
hay_suelo:		; con acarreo, no
	push bc			;5946
	push de			;5947
	push hl			;5948
	ld a,(ix+001h)		;5949   ; su linea
	cp 096h		;594c   ; el de abajo del todo
	jr nc,hay_donde_pisar		;594e
	cp 006h		;5950   ; por encima de la pantalla
	jr c,no_hay_suelo		;5952
	add a,00ah		;5954
	ld e,a			;5956
	ld a,(ix+000h)		;5957   ; su columna
	add a,(ix+010h)		;595a   ; donde empieza su cuerpo, a lo ancho
	ld d,a			;595d
	call que_hay_ahi		;595e   ; que hay ahi
	ld c,000h		;5961
	ld a,(0ec48h)		;5963   ; desde que caracter es suelo
	dec a			;5966
	cp (hl)			;5967   ; desde ahi, es suelo
	jp nc,el_otro_pie		;5968
	ld c,002h		;596b   ; con ese pie
el_otro_pie:
	ld a,d			;596d
	add a,(ix+012h)		;596e   ; el ancho de su cuerpo
	ld d,a			;5971
	call que_hay_ahi		;5972   ; que hay ahi
	ld a,(0ec48h)		;5975   ; desde que caracter es suelo
	dec a			;5978
	cp (hl)			;5979   ; desde ahi, es suelo
	jr nc,cuantos_pies		;597a
	inc c			;597c
cuantos_pies:
	ld a,c			;597d
	and a			;597e
	jr z,no_hay_suelo		;597f
	cp 003h		;5981   ; los dos
	jr z,hay_donde_pisar		;5983
	ld a,004h		;5985   ; con uno solo, resbala
	dec c			;5987
	jr nz,resbala		;5988
	neg		;598a   ; hacia el otro lado
resbala:
	add a,(ix+000h)		;598c   ; su columna
	sub 00eh		;598f   ; sin salirse de la pantalla
	cp 0e4h		;5991   ; por la derecha
	jr nc,hay_donde_pisar		;5993
	add a,00eh		;5995
	ld (ix+000h),a		;5997   ; su columna
	and a			;599a
	jr hay_donde_pisar		;599b
no_hay_suelo:
	scf			;599d
hay_donde_pisar:
	ccf			;599e
	pop hl			;599f
	pop de			;59a0
	pop bc			;59a1
	ret			;59a2
lee_la_palanca:		; a, de quien
	push bc			;59a3
	and a			;59a4
	jr nz,palanca_del_rojo		;59a5
	call palanca		;59a7   ; las flechas
	and a			;59aa
	jr nz,palanca_leida		;59ab
	ld a,001h		;59ad   ; o la primera palanca
	call palanca		;59af   ; que es la del azul
	jp palanca_leida		;59b2
palanca_del_rojo:
	ld a,002h		;59b5
	call palanca		;59b7   ; la segunda
palanca_leida:
	pop bc			;59ba
	ret			;59bb

; ----------------------------------------------------------------------
; ===== EL ORDENADOR =====
; ----------------------------------------------------------------------
piensa:		; sale en a que palanca mueve
	push bc			;59bc
	ld a,(0c112h)		;59bd   ; lo listo que es el ordenador, de 0 a 3
	and a			;59c0   ; de los torpes
	ld c,007h		;59c1   ; una de cada ocho veces
	jr nz,el_segundo		;59c3
	ld b,000h		;59c5
	call al_azar		;59c7   ; el torpe: nada, casi siempre
	and c			;59ca
	jp nz,decidido		;59cb
	call al_azar		;59ce   ; o cualquier cosa
	and 007h		;59d1   ; en una de las ocho direcciones
	inc a			;59d3
	ld b,a			;59d4
	jp decidido		;59d5
el_segundo:
	dec a			;59d8
	jr nz,el_tercero		;59d9
	ld b,000h		;59db
	call al_azar		;59dd   ; una de cada ocho, al azar
	and c			;59e0
	jp z,cualquier_cosa		;59e1
	call al_azar		;59e4   ; una de cada cuatro
	and 003h		;59e7
	jp nz,decidido		;59e9
	ld b,005h		;59ec   ; agacharse
	jp decidido		;59ee
cualquier_cosa:
	call al_azar		;59f1   ; sale en a
	and 007h		;59f4
	inc a			;59f6
	ld b,a			;59f7
	jp decidido		;59f8
el_tercero:
	dec a			;59fb
	jr nz,el_mas_listo		;59fc
	ld b,000h		;59fe
	call al_azar		;5a00   ; una de cada ocho, hacia el otro
	and c			;5a03
	jp z,hacia_el_otro		;5a04
	call al_azar		;5a07   ; una de cada cuatro
	and 003h		;5a0a
	jp nz,decidido		;5a0c
	ld b,005h		;5a0f   ; agacharse
	jp decidido		;5a11
hacia_el_otro:
	call al_azar		;5a14   ; sale en a
	ld b,001h		;5a17   ; una de cada dieciseis, saltar
	and 00fh		;5a19
	jr z,decidido		;5a1b
	ld a,(ix+002h)		;5a1d   ; a donde apunta; los bits 6 y 7, si anda
	and 00eh		;5a20   ; hacia donde apunta el fusil
	rrca			;5a22   ; en ocho direcciones
	inc a			;5a23
	ld b,a			;5a24
	jp decidido		;5a25
el_mas_listo:
	ld a,(iy+009h)		;5a28   ; lo que falta para poder tirar otro
	cp 0a0h		;5a2b   ; el otro acaba de disparar
	jr c,sin_peligro		;5a2d
	call al_azar		;5a2f   ; no
	ld b,001h		;5a32   ; una de cada cuatro, saltar
	and 003h		;5a34
	jr z,decidido		;5a36
	ld b,005h		;5a38   ; y si no, agacharse
	jp decidido		;5a3a
sin_peligro:
	ld b,000h		;5a3d
	call al_azar		;5a3f   ; una de cada ocho, hacia el otro
	and c			;5a42
	jp nz,decidido		;5a43
	call al_azar		;5a46   ; sale en a
	ld b,001h		;5a49   ; una de cada dieciseis, saltar
	and 00fh		;5a4b
	jr z,decidido		;5a4d
	ld a,(ix+002h)		;5a4f   ; a donde apunta; los bits 6 y 7, si anda
	and 00eh		;5a52   ; hacia donde apunta el fusil
	rrca			;5a54
	inc a			;5a55
	ld b,a			;5a56
	jp decidido		;5a57
nada:
	ld b,000h		;5a5a
decidido:
	ld a,b			;5a5c
	pop bc			;5a5d
	ret			;5a5e

; ----------------------------------------------------------------------
; ===== LAS PATADAS Y LO QUE SE PISA =====
; ----------------------------------------------------------------------
mira_las_patadas:
	push bc			;5a5f
	push de			;5a60
	push hl			;5a61
	ld hl,(0c585h)		;5a62   ; el azul: la columna
	ld de,(0c5a5h)		;5a65   ; el rojo: la columna
	ld b,000h		;5a69
	ld a,h			;5a6b
	sub d			;5a6c   ; a que distancia, a lo alto
	jr nc,a_lo_ancho		;5a6d
	ld b,002h		;5a6f   ; uno esta mas abajo
	neg		;5a71   ; cambia de signo
a_lo_ancho:
	ld d,a			;5a73
	res 1,b		;5a74
	ld a,l			;5a76
	sub e			;5a77   ; a que distancia, a lo ancho
	jr nc,estan_cerca		;5a78
	inc b			;5a7a
	neg		;5a7b   ; cambia de signo
estan_cerca:
	ld e,a			;5a7d
	cp 011h		;5a7e   ; a mas de 16 puntos, no
	jp nc,no_hay_patada		;5a80
	cp 004h		;5a83   ; a menos de 4, tampoco
	jp c,no_hay_patada		;5a85
	inc hl			;5a88
	ld a,d			;5a89
	cp 010h		;5a8a   ; ni a distinta altura
	jp nc,no_hay_patada		;5a8c
	ld a,(0c587h)		;5a8f   ; el azul: a donde apunta, y si anda
	and 0c0h		;5a92   ; el azul anda
	jr z,anda_el_rojo		;5a94
	rlca			;5a96   ; los bits altos, abajo
	xor b			;5a97
	and 001h		;5a98   ; hacia el rojo
	jr z,anda_el_rojo		;5a9a
	set 2,b		;5a9c   ; es el que pega
anda_el_rojo:
	ld a,(0c5a7h)		;5a9e   ; el rojo: a donde apunta, y si anda
	and 0c0h		;5aa1   ; el rojo anda
	jr z,quien_pega		;5aa3
	rlca			;5aa5   ; los bits altos, abajo
	cpl			;5aa6
	xor b			;5aa7
	and 001h		;5aa8   ; hacia el azul
	jr z,quien_pega		;5aaa
	set 3,b		;5aac   ; es el que pega
quien_pega:
	ld a,b			;5aae
	and 00ch		;5aaf
	jr z,no_hay_patada		;5ab1
	cp 00ch		;5ab3   ; los dos a la vez
	jr nz,prepara_la_patada		;5ab5
	ld b,a			;5ab7
	ld a,r		;5ab8   ; a suertes
	and 008h		;5aba
	add a,b			;5abc
	ld b,a			;5abd
prepara_la_patada:
	ld hl,0c585h		;5abe   ; el azul: la columna
	ld de,0c5a5h		;5ac1   ; el rojo: la columna
	ld c,001h		;5ac4
	bit 3,b		;5ac6
	jr z,pega		;5ac8
	ex de,hl			;5aca
	ld c,000h		;5acb
pega:
	push de			;5acd
	pop ix		;5ace
	inc hl			;5ad0
	inc hl			;5ad1
	ld a,(hl)			;5ad2
	res 6,(hl)		;5ad3   ; deja de andar
	res 7,(hl)		;5ad5
	ld de,00005h		;5ad7   ; su ultimo byte: como va
	add hl,de			;5ada
	set 4,(hl)		;5adb   ; y da la patada
	set 5,(hl)		;5add
	ld d,003h		;5adf   ; hacia un lado
	add a,a			;5ae1   ; por 2
	jr nc,recibe_la_patada		;5ae2
	ld d,00dh		;5ae4   ; o hacia el otro
recibe_la_patada:
	ld a,d			;5ae6
	call empujon		;5ae7   ; sale despedido
	ld (ix+005h),d		;5aea   ; lo que le queda de empujon
	ld (ix+003h),e		;5aed   ; el salto: FFh, en el suelo
	ld a,c			;5af0
	ld c,(ix+016h)		;5af1   ; lo que le quita una patada
	call quita_energia		;5af4   ; y pierde energia
	xor 001h		;5af7
	ld bc,0000ah		;5af9   ; cien puntos
	call suma_puntos		;5afc   ; al que la ha dado
	ld hl,0686ah		;5aff   ; el sonido
	call efecto		;5b02   ; hl, cual
no_hay_patada:
	pop hl			;5b05
	pop de			;5b06
	pop bc			;5b07
	ret			;5b08
mira_lo_que_tocan:
	push bc			;5b09
	push de			;5b0a
	push hl			;5b0b
	push ix		;5b0c
	ld ix,0c585h		;5b0e   ; el azul: la columna
	ld b,002h		;5b12   ; los dos
mira_lo_que_toca_uno:
	push bc			;5b14
	ld a,(ix+001h)		;5b15   ; su linea
	add a,(ix+011h)		;5b18   ; donde empieza su cuerpo, a lo alto
	ld e,a			;5b1b
	ld a,(ix+000h)		;5b1c   ; su columna
	add a,(ix+010h)		;5b1f   ; donde empieza su cuerpo, a lo ancho
	ld d,a			;5b22
	call que_hay_ahi		;5b23   ; desde la esquina de su cuerpo
	ld a,(0ec46h)		;5b26   ; el caracter del rombo, que da energia
	ld d,a			;5b29
	ld a,(0ec47h)		;5b2a   ; el caracter de la cruz, que la quita
	ld e,a			;5b2d
	ld a,022h		;5b2e   ; el alto de un robot
	ld b,020h		;5b30   ; mas una casilla
	ld c,008h		;5b32   ; tres filas
	bit 2,(ix+007h)		;5b34   ; como esta: 80h, lo lleva el ordenador; 8, agachado; 4, ha caido
	jr nz,una_fila		;5b38   ; ha caido
	inc (ix+019h)		;5b3a   ; si es una bola
	dec (ix+019h)		;5b3d   ; si es una bola
	jr nz,una_fila		;5b40
	ld a,014h		;5b42   ; el de una bola
	ld b,010h		;5b44
	ld c,000h		;5b46
	bit 3,(ix+007h)		;5b48   ; como esta: 80h, lo lleva el ordenador; 8, agachado; 4, ha caido
	jr z,una_fila		;5b4c
	dec a			;5b4e   ; agachado, algo menos
una_fila:
	push hl			;5b4f
una_casilla:
	ex af,af'			;5b50   ; lo guarda en los de repuesto
	ld a,(hl)			;5b51
	cp e			;5b52   ; la cruz
	jr z,toca_la_cruz		;5b53
	cp d			;5b55   ; el rombo
	jr z,toca_el_rombo		;5b56
	inc hl			;5b58
	inc c			;5b59
	ex af,af'			;5b5a   ; y lo recupera
	sub 010h		;5b5b   ; dieciseis puntos de ancho
	jr nc,una_casilla		;5b5d
	pop hl			;5b5f
	add a,010h		;5b60
	dec a			;5b62
	jp z,el_robot_siguiente		;5b63
	add a,b			;5b66   ; la fila de abajo
	push bc			;5b67
	ld bc,00020h		;5b68   ; un renglon de la pantalla
	add hl,bc			;5b6b
	pop bc			;5b6c
	jp una_fila		;5b6d
toca_la_cruz:
	push bc			;5b70
	ld a,000h		;5b71
	call cambia_una_casilla		;5b73   ; desaparece
	ld bc,01728h		;5b76   ; donde esta en la pantalla
	add hl,bc			;5b79
	ld bc,00f09h		;5b7a
	ld a,l			;5b7d
	and 01fh		;5b7e
	add a,a			;5b80   ; por 8
	add a,a			;5b81
	add a,a			;5b82
	sub 004h		;5b83
	jr nc,salta_la_cruz		;5b85
	set 7,c		;5b87   ; por la izquierda
	set 7,b		;5b89
	add a,020h		;5b8b
salta_la_cruz:
	ld d,a			;5b8d
	ld a,l			;5b8e
	and 0e0h		;5b8f
	srl h		;5b91   ; entre 2
	rra			;5b93   ; entre 2
	srl h		;5b94   ; entre 2
	rra			;5b96   ; entre 2
	sub 005h		;5b97
	ld e,a			;5b99
	call un_destello		;5b9a   ; un destello
	pop bc			;5b9d
	pop hl			;5b9e
	ld b,000h		;5b9f
	ld hl,05c01h		;5ba1   ; por donde la ha tocado
	add hl,bc			;5ba4   ; el que toca
	ld a,(hl)			;5ba5
	call empujon		;5ba6   ; sale despedido
	ld (ix+005h),d		;5ba9   ; lo que le queda de empujon
	ld (ix+003h),e		;5bac   ; el salto: FFh, en el suelo
	pop bc			;5baf
	push bc			;5bb0
	ld a,b			;5bb1
	and 001h		;5bb2
	ld c,032h		;5bb4   ; cincuenta menos
	call quita_energia		;5bb6   ; de energia
	ld hl,06856h		;5bb9   ; el sonido
	call efecto		;5bbc   ; hl, cual
	jp el_robot_siguiente		;5bbf
toca_el_rombo:
	ld a,(ix+007h)		;5bc2   ; como esta: 80h, lo lleva el ordenador; 8, agachado; 4, ha caido
	and 004h		;5bc5
	jp nz,sigue_mirando		;5bc7   ; ya habia caido
	call cambia_una_casilla		;5bca   ; desaparece
	pop hl			;5bcd
	ld a,(ix+006h)		;5bce   ; su energia
	add a,032h		;5bd1   ; cincuenta mas
	jr c,a_tope		;5bd3
	cp 0fbh		;5bd5   ; sin pasar de 250
	jr c,mas_energia		;5bd7
a_tope:
	ld a,0fah		;5bd9
mas_energia:
	ld (ix+006h),a		;5bdb   ; su energia
	pop bc			;5bde
	push bc			;5bdf
	ld a,b			;5be0
	and 001h		;5be1
	ld c,000h		;5be3
	call quita_energia		;5be5   ; la escribe
	ld hl,068b8h		;5be8   ; el sonido
	call efecto		;5beb   ; hl, cual
	jr el_robot_siguiente		;5bee
sigue_mirando:
	pop hl			;5bf0
el_robot_siguiente:
	ld bc,00020h		;5bf1   ; 32 bytes
	add ix,bc		;5bf4
	pop bc			;5bf6
	dec b			;5bf7
	jp nz,mira_lo_que_toca_uno		;5bf8
	pop ix		;5bfb
	pop hl			;5bfd
	pop de			;5bfe
	pop bc			;5bff
	ret			;5c00

; ----------------------------------------------------------------------
; DATOS empujon_de_la_cruz: Segun por donde la toque
;   0x5c01..0x5c0f  (14 bytes)
DATA_empujon_de_la_cruz:
	defb 006h,00ah,004h,00ch,003h,00dh,002h,00eh,006h,008h,00ah,002h,000h,00eh	; 5c01  ..............

; ======================================================================
; CODIGO 0x5c0f..0x5ce3  (212 bytes)
; ======================================================================


ajustes_de_fabrica_2:
	ld hl,0c585h		;5c0f   ; el azul: la columna
	ld de,0c586h		;5c12   ; el azul: la linea
	ld bc,0003fh		;5c15   ; las dos fichas, a cero
	ld (hl),000h		;5c18   ; el azul: la columna
	ldir		;5c1a   ; 63 bytes
	ld hl,05ce3h		;5c1c
	ld de,0c577h		;5c1f   ; los ajustes del azul: salto, paso, rayo, patada y tres colores
	ld bc,0000eh		;5c22   ; siete ajustes cada uno
	ldir		;5c25   ; 14 bytes
	ret			;5c27
aplica_los_ajustes:
	push bc			;5c28
	push de			;5c29
	push hl			;5c2a
	push ix		;5c2b
	ld ix,0c585h		;5c2d   ; el azul: la columna
	ld iy,0c577h		;5c31   ; los ajustes del azul: salto, paso, rayo, patada y tres colores
	ld a,(0c100h)		;5c35   ; cuantas personas juegan: 0, ninguna; 1 o 2
	and a			;5c38   ; no juega nadie
	jr nz,los_del_azul		;5c39
	ld iy,05ce3h		;5c3b   ; en la demostracion, los de fabrica
los_del_azul:
	ld b,000h		;5c3f
	ld c,(iy+000h)		;5c41   ; el salto
	ld hl,05cf1h		;5c44   ; lo que salta
	add hl,bc			;5c47   ; el que toca
	ld a,(hl)			;5c48
	ld (ix+018h),a		;5c49   ; lo que salta
	ld c,(iy+001h)		;5c4c   ; el paso
	ld hl,05cf6h		;5c4f   ; lo que anda
	add hl,bc			;5c52   ; el que toca
	ld a,(hl)			;5c53
	ld (ix+017h),a		;5c54   ; lo que anda de un paso
	ld c,(iy+002h)		;5c57   ; el rayo
	sla c		;5c5a   ; por 2
	ld hl,05cfbh		;5c5c   ; lo que gasta
	add hl,bc			;5c5f   ; el que toca
	ld a,(hl)			;5c60
	inc hl			;5c61
	ld (ix+015h),a		;5c62   ; lo que gasta al disparar
	ld a,(hl)			;5c65
	ld (ix+034h),a		;5c66   ; y lo que le quita al rojo
	ld c,(iy+003h)		;5c69   ; la patada
	ld hl,05d01h		;5c6c   ; la patada
	add hl,bc			;5c6f   ; el que toca
	ld a,(hl)			;5c70
	ld (ix+036h),a		;5c71   ; el rojo: lo que le quita una patada
	ld a,(0c100h)		;5c74   ; cuantas personas juegan: 0, ninguna; 1 o 2
	dec a			;5c77   ; con una persona
	jr nz,los_del_rojo		;5c78
	ld iy,05ce3h		;5c7a   ; el rojo lleva los de fabrica
los_del_rojo:
	ld b,000h		;5c7e
	ld c,(iy+007h)		;5c80   ; el salto del rojo
	ld hl,05cf1h		;5c83   ; lo que salta
	add hl,bc			;5c86   ; el que toca
	ld a,(hl)			;5c87
	ld (ix+038h),a		;5c88   ; el rojo: lo que salta
	ld c,(iy+008h)		;5c8b   ; el paso del rojo
	ld hl,05cf6h		;5c8e   ; lo que anda
	add hl,bc			;5c91   ; el que toca
	ld a,(hl)			;5c92
	ld (ix+037h),a		;5c93   ; el rojo: lo que anda de un paso
	ld c,(iy+009h)		;5c96   ; el rayo del rojo
	sla c		;5c99   ; por 2
	ld hl,05cfbh		;5c9b   ; lo que gasta
	add hl,bc			;5c9e   ; el que toca
	ld a,(hl)			;5c9f
	inc hl			;5ca0
	ld (ix+035h),a		;5ca1   ; el rojo: lo que gasta al disparar
	ld a,(hl)			;5ca4
	ld (ix+014h),a		;5ca5   ; y lo que le quita al azul
	ld c,(iy+00ah)		;5ca8   ; la patada del rojo
	ld hl,05d01h		;5cab   ; la patada
	add hl,bc			;5cae   ; el que toca
	ld a,(hl)			;5caf
	ld (ix+016h),a		;5cb0   ; lo que le quita una patada
	ld iy,0c577h		;5cb3   ; los colores, los elegidos
	ld a,(iy+005h)		;5cb7   ; el color de la otra
	rlca			;5cba   ; los bits altos, abajo
	rlca			;5cbb
	rlca			;5cbc
	rlca			;5cbd
	or (iy+004h)		;5cbe   ; el color de una parte
	ld (ix+008h),a		;5cc1   ; sus dos colores
	ld a,(iy+006h)		;5cc4   ; el color del fusil
	ld (ix+009h),a		;5cc7   ; el color de su fusil
	ld a,(iy+00ch)		;5cca   ; el color de la otra del rojo
	rlca			;5ccd   ; los bits altos, abajo
	rlca			;5cce
	rlca			;5ccf
	rlca			;5cd0
	or (iy+00bh)		;5cd1   ; el color de una parte del rojo
	ld (ix+028h),a		;5cd4   ; el rojo: sus dos colores
	ld a,(iy+00dh)		;5cd7   ; el color del fusil del rojo
	ld (ix+029h),a		;5cda   ; el rojo: el color de su fusil
	pop ix		;5cdd
	pop hl			;5cdf
	pop de			;5ce0
	pop bc			;5ce1
	ret			;5ce2

; ----------------------------------------------------------------------
; DATOS ajustes_de_fabrica: Los siete de cada uno
;   0x5ce3..0x5cf1  (14 bytes)
DATA_ajustes_de_fabrica:
	defb 002h,001h,000h,000h,00eh,004h,006h,002h,001h,000h,000h,00eh,006h,004h	; 5ce3  ..............

; ----------------------------------------------------------------------
; DATOS saltos: 16, 18, 20, 22 y 24
;   0x5cf1..0x5cf6  (5 bytes)
DATA_saltos:
	defb 010h,012h,014h,016h,018h	; 5cf1

; ----------------------------------------------------------------------
; DATOS pasos: De 3 a 7
;   0x5cf6..0x5cfb  (5 bytes)
DATA_pasos:
	defb 003h,004h,005h,006h,007h	; 5cf6

; ----------------------------------------------------------------------
; DATOS rayos: Lo que gasta y lo que quita
;   0x5cfb..0x5d01  (6 bytes)
DATA_rayos:
	defb 001h,00ah,002h,00fh,003h,014h	; 5cfb

; ----------------------------------------------------------------------
; DATOS patadas: 5, 10 y 15
;   0x5d01..0x5d04  (3 bytes)
DATA_patadas:
	defb 005h,00ah,00fh	; 5d01

; ----------------------------------------------------------------------
; DATOS cuerpos: Por postura, el rectangulo que ocupa
;   0x5d04..0x5d3c  (56 bytes)
DATA_cuerpos:
	defb 0fah,0f0h,00ch,01ah,0fah,0f1h,00ch,019h,0fah,0f1h,00ch,019h,0fah,0f1h,00ch,019h	; 5d04  ................
	defb 0fah,0f1h,00ch,019h,0fah,0f0h,00ch,01ah,0fah,0f0h,00ch,01ah,0fbh,0f0h,00ah,01ch	; 5d14  ................
	defb 0fah,0f1h,00ch,019h,0fah,0f1h,00ch,019h,0fah,0f1h,00ch,019h,0fah,0f6h,00ch,013h	; 5d24  ................
	defb 0f2h,001h,01ch,008h,0fbh,0fbh,00bh,00bh	; 5d34  ........

; ----------------------------------------------------------------------
; DATOS bola_y_restos: El de la bola, y un trozo repetido del programa
;   0x5d3c..0x5d69  (45 bytes)
DATA_bola_y_restos:
	defb 0e5h,0d5h,021h,05bh,05dh,03eh,000h,05eh,0cdh,0adh,069h,0feh,007h,020h,006h,0f5h	; 5d3c  ..![]>.^..i.. ..
	defb 07eh,032h,0d7h,0c5h,0f1h,023h,03ch,0feh,00eh,0c2h,043h,05dh,0d1h,0e1h,0c9h,000h	; 5d4c  ~2...#<...C]....
	defb 000h,000h,000h,000h,000h,000h,0bfh,000h,000h,000h,000h,000h,000h	; 5d5c  .............

; ======================================================================
; CODIGO 0x5d69..0x5f8f  (550 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL SONIDO =====
; ----------------------------------------------------------------------
efecto:		; hl, cual
	push de			;5d69
	push hl			;5d6a
	ld a,(0c5c5h)		;5d6b   ; lo que le queda al efecto
	and a			;5d6e   ; no suena ninguno
	jr z,empieza_el_efecto		;5d6f   ; no suena otro
	ld a,(0c5c6h)		;5d71   ; cuanto importa el efecto
	cp (hl)			;5d74   ; importa mas el que suena
	jr c,efecto_puesto		;5d75
empieza_el_efecto:
	ld a,(hl)			;5d77
	inc hl			;5d78
	ld (0c5c6h),a		;5d79   ; cuanto importa el efecto
	ld a,(hl)			;5d7c
	inc hl			;5d7d
	ld (0c5c5h),a		;5d7e   ; lo que le queda al efecto
un_registro_del_efecto:
	ld a,(hl)			;5d81
	inc hl			;5d82
	ld e,(hl)			;5d83
	inc hl			;5d84
	cp 00eh		;5d85   ; se acabo
	jr nc,efecto_puesto		;5d87
	cp 007h		;5d89   ; el mezclador se junta con la musica
	jr nz,manda_ese_registro		;5d8b
	ld a,(0c5d7h)		;5d8d   ; que voces suenan
	and e			;5d90
	or (hl)			;5d91
	and 03fh		;5d92   ; sin tocar los mandos
	or 080h		;5d94
	inc hl			;5d96
	ld (0c5d7h),a		;5d97   ; que voces suenan
	ld e,a			;5d9a
	ld a,007h		;5d9b
manda_ese_registro:
	call escribe_un_registro_del_sonido		;5d9d   ; a, cual; e, que
	jp un_registro_del_efecto		;5da0
efecto_puesto:
	pop hl			;5da3
	pop de			;5da4
	ret			;5da5
acaba_el_efecto:
	ld a,(0c5c5h)		;5da6   ; lo que le queda al efecto
	sub 001h		;5da9
	ret c			;5dab
	ld (0c5c5h),a		;5dac   ; lo que le queda al efecto
	ret			;5daf
empieza_la_musica:		; hl, cual
	di			;5db0
	push bc			;5db1
	push de			;5db2
	push hl			;5db3
	ld a,(hl)			;5db4
	inc hl			;5db5
	ld (0c5c8h),a		;5db6   ; la velocidad de la musica
	ld a,(hl)			;5db9
	inc hl			;5dba
	ld (0c5c9h),a		;5dbb   ; la forma del volumen
	ld e,a			;5dbe
	ld a,00dh		;5dbf   ; la forma del volumen
	call escribe_un_registro_del_sonido		;5dc1   ; a, cual; e, que
	ld e,(hl)			;5dc4
	inc hl			;5dc5
	ld a,00bh		;5dc6   ; lo que dura, la parte baja
	call escribe_un_registro_del_sonido		;5dc8   ; a, cual; e, que
	ld e,(hl)			;5dcb
	inc hl			;5dcc
	ld a,00ch		;5dcd   ; y la alta
	call escribe_un_registro_del_sonido		;5dcf   ; a, cual; e, que
	ld a,03fh		;5dd2   ; todas cerradas
	ld e,(hl)			;5dd4
	inc hl			;5dd5
	bit 7,e		;5dd6
	jr nz,voz_B		;5dd8
	res 0,a		;5dda   ; la voz A suena
voz_B:
	ex af,af'			;5ddc   ; lo guarda en los de repuesto
	ld a,e			;5ddd
	ld (0c5d4h),a		;5dde   ; el volumen de la voz A; con el bit 7, no toca
	ld e,(hl)			;5de1
	inc hl			;5de2
	ld d,(hl)			;5de3
	inc hl			;5de4
	ld (0c5cah),de		;5de5   ; por donde va la voz A
	ex af,af'			;5de9   ; y lo recupera
	ld e,(hl)			;5dea
	inc hl			;5deb
	bit 7,e		;5dec
	jr nz,voz_C		;5dee
	res 1,a		;5df0   ; suena
voz_C:
	ex af,af'			;5df2   ; y lo recupera
	ld a,e			;5df3
	ld (0c5d5h),a		;5df4   ; el volumen de la voz B; con el bit 7, no toca
	ld e,(hl)			;5df7
	inc hl			;5df8
	ld d,(hl)			;5df9
	inc hl			;5dfa
	ld (0c5cch),de		;5dfb   ; por donde va la voz B
	ex af,af'			;5dff   ; y lo recupera
	ld e,(hl)			;5e00
	inc hl			;5e01
	bit 7,e		;5e02
	jr nz,abre_las_voces		;5e04
	res 2,a		;5e06   ; suena
abre_las_voces:
	ex af,af'			;5e08   ; y lo recupera
	ld a,e			;5e09
	ld (0c5d6h),a		;5e0a   ; el volumen de la voz C; con el bit 7, no toca
	ld e,(hl)			;5e0d
	inc hl			;5e0e
	ld d,(hl)			;5e0f
	inc hl			;5e10
	ld (0c5ceh),de		;5e11   ; por donde va la voz C
	ex af,af'			;5e15   ; y lo recupera
	and 03fh		;5e16
	or 080h		;5e18
	ld e,a			;5e1a
	ld (0c5d7h),a		;5e1b   ; que voces suenan
	ld a,007h		;5e1e
	call escribe_un_registro_del_sonido		;5e20   ; a, cual; e, que
	ld a,001h		;5e23   ; que las tres empiecen ya
	ld (0c5d0h),a		;5e25   ; lo que falta para el paso siguiente
	ld (0c5d1h),a		;5e28   ; lo que le queda a la nota de A
	ld (0c5d2h),a		;5e2b   ; lo que le queda a la nota de B
	ld (0c5d3h),a		;5e2e   ; lo que le queda a la nota de C
	xor a			;5e31
	ld (0c5c7h),a		;5e32   ; las vueltas que ha dado la musica
	pop hl			;5e35
	pop de			;5e36
	pop bc			;5e37
	ei			;5e38
	ret			;5e39
sigue_la_musica:
	push bc			;5e3a
	push de			;5e3b
	push hl			;5e3c
	ld hl,0c5d0h		;5e3d   ; lo que falta para el paso siguiente
	dec (hl)			;5e40   ; lo que falta para el paso siguiente
	jp nz,acaba_la_musica		;5e41   ; aun no toca
	ld a,(0c5c8h)		;5e44   ; la velocidad de la musica
	ld (hl),a			;5e47
	exx			;5e48
	ld h,000h		;5e49
	exx			;5e4b
	ld a,(0c5d4h)		;5e4c   ; el volumen de la voz A; con el bit 7, no toca
	bit 7,a		;5e4f
	jr nz,voz_B_2		;5e51   ; la voz A no suena
	ld hl,0c5d1h		;5e53   ; lo que le queda a la nota de A
	dec (hl)			;5e56   ; lo que le queda a la nota de A
	jr nz,voz_B_2		;5e57
	ld hl,(0c5cah)		;5e59   ; por donde va la voz A
	ex af,af'			;5e5c   ; y lo recupera
lee_la_voz_A:
	ld a,(hl)			;5e5d
	inc hl			;5e5e
	cp 0ffh		;5e5f   ; vuelve a otro sitio
	jr nz,nota_de_la_A		;5e61
	ld e,(hl)			;5e63
	inc hl			;5e64
	ld d,(hl)			;5e65
	ld hl,0c5c7h		;5e66   ; las vueltas que ha dado la musica
	inc (hl)			;5e69   ; las vueltas que ha dado la musica
	ex de,hl			;5e6a
	jp lee_la_voz_A		;5e6b
nota_de_la_A:
	and a			;5e6e
	jr nz,toca_la_A		;5e6f
	ex af,af'			;5e71   ; y lo recupera
	xor a			;5e72   ; cero: silencio
	ex af,af'			;5e73   ; y lo recupera
toca_la_A:
	call periodo_de_la_nota		;5e74   ; a, cual; sale en e y d
	ld a,000h		;5e77   ; el tono
	call escribe_un_registro_del_sonido		;5e79   ; a, cual; e, que
	ld e,d			;5e7c
	ld a,001h		;5e7d   ; su parte alta
	call escribe_un_registro_del_sonido		;5e7f   ; a, cual; e, que
	ld a,(hl)			;5e82
	inc hl			;5e83
	call lo_que_dura		;5e84   ; a, en potencias de dos
	ld (0c5d1h),a		;5e87   ; lo que le queda a la nota de A
	ex af,af'			;5e8a   ; y lo recupera
	exx			;5e8b
	ld h,a			;5e8c
	exx			;5e8d
	ld e,a			;5e8e
	ld a,008h		;5e8f   ; y el volumen
	call escribe_un_registro_del_sonido		;5e91   ; a, cual; e, que
	ld (0c5cah),hl		;5e94   ; por donde va la voz A
voz_B_2:
	ld a,(0c5d5h)		;5e97   ; el volumen de la voz B; con el bit 7, no toca
	bit 7,a		;5e9a
	jr nz,voz_C_2		;5e9c   ; no suena
	ld hl,0c5d2h		;5e9e   ; lo que le queda a la nota de B
	dec (hl)			;5ea1   ; lo que le queda a la nota de B
	jr nz,voz_C_2		;5ea2
	ld hl,(0c5cch)		;5ea4   ; por donde va la voz B
	ex af,af'			;5ea7   ; y lo recupera
lee_la_voz_B:
	ld a,(hl)			;5ea8
	inc hl			;5ea9
	cp 0ffh		;5eaa   ; vuelve a otro sitio
	jr nz,nota_de_la_B		;5eac
	ld e,(hl)			;5eae
	inc hl			;5eaf
	ld d,(hl)			;5eb0
	ex de,hl			;5eb1
	jp lee_la_voz_B		;5eb2
nota_de_la_B:
	and a			;5eb5
	jr nz,toca_la_B		;5eb6
	ex af,af'			;5eb8   ; y lo recupera
	xor a			;5eb9   ; cero: silencio
	ex af,af'			;5eba   ; y lo recupera
toca_la_B:
	call periodo_de_la_nota		;5ebb   ; a, cual; sale en e y d
	ld a,002h		;5ebe   ; el tono
	call escribe_un_registro_del_sonido		;5ec0   ; a, cual; e, que
	ld e,d			;5ec3
	ld a,003h		;5ec4   ; su parte alta
	call escribe_un_registro_del_sonido		;5ec6   ; a, cual; e, que
	ld a,(hl)			;5ec9
	inc hl			;5eca
	call lo_que_dura		;5ecb   ; a, en potencias de dos
	ld (0c5d2h),a		;5ece   ; lo que le queda a la nota de B
	ex af,af'			;5ed1   ; y lo recupera
	exx			;5ed2
	ld l,a			;5ed3
	or h			;5ed4
	ld h,a			;5ed5
	ld a,l			;5ed6
	exx			;5ed7
	ld e,a			;5ed8
	ld a,009h		;5ed9   ; y el volumen
	call escribe_un_registro_del_sonido		;5edb   ; a, cual; e, que
	ld (0c5cch),hl		;5ede   ; por donde va la voz B
voz_C_2:
	ld a,(0c5d6h)		;5ee1   ; el volumen de la voz C; con el bit 7, no toca
	bit 7,a		;5ee4
	jr nz,vuelve_a_empezar_el_volumen		;5ee6   ; no suena
	ld hl,0c5d3h		;5ee8   ; lo que le queda a la nota de C
	dec (hl)			;5eeb   ; lo que le queda a la nota de C
	jr nz,vuelve_a_empezar_el_volumen		;5eec
	ld hl,(0c5ceh)		;5eee   ; por donde va la voz C
	ex af,af'			;5ef1   ; y lo recupera
lee_la_voz_C:
	ld a,(hl)			;5ef2
	inc hl			;5ef3
	cp 0ffh		;5ef4   ; vuelve a otro sitio
	jr nz,nota_de_la_C		;5ef6
	ld e,(hl)			;5ef8
	inc hl			;5ef9
	ld d,(hl)			;5efa
	ex de,hl			;5efb
	jp lee_la_voz_C		;5efc
nota_de_la_C:
	and a			;5eff
	jr nz,toca_la_C		;5f00
	ex af,af'			;5f02   ; y lo recupera
	xor a			;5f03   ; cero: silencio
	ex af,af'			;5f04   ; y lo recupera
toca_la_C:
	call periodo_de_la_nota		;5f05   ; a, cual; sale en e y d
	ld a,004h		;5f08   ; el tono
	call escribe_un_registro_del_sonido		;5f0a   ; a, cual; e, que
	ld e,d			;5f0d
	ld a,005h		;5f0e   ; su parte alta
	call escribe_un_registro_del_sonido		;5f10   ; a, cual; e, que
	ld a,(hl)			;5f13
	inc hl			;5f14
	call lo_que_dura		;5f15   ; a, en potencias de dos
	ld (0c5d3h),a		;5f18   ; lo que le queda a la nota de C
	ex af,af'			;5f1b   ; y lo recupera
	exx			;5f1c
	ld l,a			;5f1d
	or h			;5f1e
	ld h,a			;5f1f
	ld a,l			;5f20
	exx			;5f21
	ld e,a			;5f22
	ld a,00ah		;5f23   ; y el volumen
	call escribe_un_registro_del_sonido		;5f25   ; a, cual; e, que
	ld (0c5ceh),hl		;5f28   ; por donde va la voz C
vuelve_a_empezar_el_volumen:
	exx			;5f2b
	ld a,h			;5f2c
	exx			;5f2d
	and 010h		;5f2e   ; alguna lo lleva
	jr z,acaba_la_musica		;5f30
	ld a,(0c5c9h)		;5f32   ; la forma del volumen
	ld e,a			;5f35
	ld a,00dh		;5f36
	call escribe_un_registro_del_sonido		;5f38   ; a, cual; e, que
acaba_la_musica:
	pop hl			;5f3b
	pop de			;5f3c
	pop bc			;5f3d
	ret			;5f3e
periodo_de_la_nota:		; a, cual; sale en e y d
	push hl			;5f3f
	dec a			;5f40
	ld l,a			;5f41
	ld h,000h		;5f42
	add hl,hl			;5f44   ; por 2
	ld de,05f8fh		;5f45   ; 84 notas
	add hl,de			;5f48
	ld e,(hl)			;5f49
	inc hl			;5f4a
	ld d,(hl)			;5f4b
	pop hl			;5f4c
	ret			;5f4d
lo_que_dura:		; a, en potencias de dos
	push bc			;5f4e
	ld c,a			;5f4f
	inc a			;5f50
	and 007h		;5f51   ; lo que dura
	ld b,a			;5f53
	ld a,001h		;5f54
dobla:
	add a,a			;5f56   ; por 2
	djnz dobla		;5f57
	bit 4,c		;5f59   ; con puntillo
	jr z,duracion_lista		;5f5b
	ld c,a			;5f5d
	rrca			;5f5e
	add a,c			;5f5f   ; la mitad mas
duracion_lista:
	pop bc			;5f60
	ret			;5f61
silencio:
	push de			;5f62
	ld e,000h		;5f63
	ld a,008h		;5f65
	call escribe_un_registro_del_sonido		;5f67   ; a, cual; e, que
	ld a,009h		;5f6a
	call escribe_un_registro_del_sonido		;5f6c   ; a, cual; e, que
	ld a,00ah		;5f6f
	call escribe_un_registro_del_sonido		;5f71   ; a, cual; e, que
	ld a,(0c5d7h)		;5f74   ; que voces suenan
	ld a,0bfh		;5f77   ; las tres voces, cerradas
	ld (0c5d7h),a		;5f79   ; que voces suenan
	ld e,a			;5f7c
	ld a,007h		;5f7d
	call escribe_un_registro_del_sonido		;5f7f   ; a, cual; e, que
	ld a,0ffh		;5f82   ; FFh: si
	ld (0c5d4h),a		;5f84   ; el volumen de la voz A; con el bit 7, no toca
	ld (0c5d5h),a		;5f87   ; el volumen de la voz B; con el bit 7, no toca
	ld (0c5d6h),a		;5f8a   ; el volumen de la voz C; con el bit 7, no toca
	pop de			;5f8d
	ret			;5f8e

; ----------------------------------------------------------------------
; DATOS notas: El periodo de 84 notas
;   0x5f8f..0x6037  (168 bytes)
DATA_notas:
	defb 05ch,00dh,09ch,00ch,0e7h,00bh,03ch,00bh,09bh,00ah,003h,00ah,073h,009h,0ebh,008h	; 5f8f  \.....<.....s...
	defb 06bh,008h,00ah,004h,080h,007h,014h,007h,0aeh,006h,04eh,006h,0f4h,005h,09eh,005h	; 5f9f  k.........N.....
	defb 04dh,005h,002h,005h,0b9h,004h,075h,004h,035h,004h,0f9h,003h,0c0h,003h,05eh,002h	; 5faf  M.....u.5.....^.
	defb 057h,003h,027h,003h,0fah,002h,0cfh,002h,0a7h,002h,081h,002h,05dh,002h,03bh,002h	; 5fbf  W.'.........].;.
	defb 01bh,002h,0fch,001h,0e0h,001h,0c5h,001h,0ach,001h,094h,001h,07dh,001h,068h,001h	; 5fcf  ............}.h.
	defb 053h,001h,040h,001h,02eh,001h,01dh,001h,00dh,001h,0feh,000h,0f0h,000h,0e2h,000h	; 5fdf  S.@.............
	defb 0d6h,000h,0cah,000h,0beh,000h,0b4h,000h,0aah,000h,0a0h,000h,097h,000h,08fh,000h	; 5fef  ................
	defb 087h,000h,07fh,000h,078h,000h,071h,000h,06bh,000h,065h,000h,05fh,000h,05ah,000h	; 5fff  ....x.q.k.e._.Z.
	defb 055h,000h,050h,000h,04ch,000h,047h,000h,043h,000h,040h,000h,03ch,000h,039h,000h	; 600f  U.P.L.G.C.@.<.9.
	defb 035h,000h,032h,000h,030h,000h,02dh,000h,02ah,000h,028h,000h,026h,000h,024h,000h	; 601f  5.2.0.-.*.(.&.$.
	defb 022h,000h,020h,000h,01eh,000h,01ch,000h	; 602f  ". .....

; ----------------------------------------------------------------------
; DATOS musica_del_combate: Y la del resultado, en 634Ah
;   0x6037..0x6398  (865 bytes)
DATA_musica_del_combate:
	defb 001h,000h,000h,010h,00ch,044h,060h,00ch,0c7h,061h,0ffh,044h,060h,025h,011h,000h	; 6037  .....D`..a.D`%..
	defb 000h,025h,011h,000h,000h,029h,011h,000h,000h,029h,011h,000h,000h,02ch,011h,000h	; 6047  .%...)...)...,..
	defb 000h,02ch,011h,000h,000h,02eh,011h,000h,000h,02eh,011h,000h,000h,02fh,011h,000h	; 6057  .,.........../..
	defb 000h,02fh,011h,000h,000h,02eh,011h,000h,000h,02eh,011h,000h,000h,02ch,011h,000h	; 6067  ./...........,..
	defb 000h,02ch,011h,000h,000h,029h,011h,000h,000h,029h,011h,000h,000h,025h,011h,000h	; 6077  .,...)...)...%..
	defb 000h,025h,011h,000h,000h,029h,011h,000h,000h,029h,011h,000h,000h,02ch,011h,000h	; 6087  .%...)...)...,..
	defb 000h,02ch,011h,000h,000h,02eh,011h,000h,000h,02eh,011h,000h,000h,02fh,011h,000h	; 6097  .,.........../..
	defb 000h,02fh,011h,000h,000h,02eh,011h,000h,000h,02eh,011h,000h,000h,02ch,011h,000h	; 60a7  ./...........,..
	defb 000h,02ch,011h,000h,000h,029h,011h,000h,000h,029h,011h,000h,000h,02ah,011h,000h	; 60b7  .,...)...)...*..
	defb 000h,02ah,011h,000h,000h,02eh,011h,000h,000h,02eh,011h,000h,000h,031h,011h,000h	; 60c7  .*...........1..
	defb 000h,031h,011h,000h,000h,033h,011h,000h,000h,033h,011h,000h,000h,034h,011h,000h	; 60d7  .1...3...3...4..
	defb 000h,034h,011h,000h,000h,033h,011h,000h,000h,033h,011h,000h,000h,031h,011h,000h	; 60e7  .4...3...3...1..
	defb 000h,031h,011h,000h,000h,02eh,011h,000h,000h,02eh,011h,000h,000h,02ah,011h,000h	; 60f7  .1...........*..
	defb 000h,02ah,011h,000h,000h,02eh,011h,000h,000h,02eh,011h,000h,000h,031h,011h,000h	; 6107  .*...........1..
	defb 000h,031h,011h,000h,000h,033h,011h,000h,000h,033h,011h,000h,000h,034h,011h,000h	; 6117  .1...3...3...4..
	defb 000h,034h,011h,000h,000h,033h,011h,000h,000h,033h,011h,000h,000h,031h,011h,000h	; 6127  .4...3...3...1..
	defb 000h,031h,011h,000h,000h,02eh,011h,000h,000h,02eh,011h,000h,000h,02ch,011h,000h	; 6137  .1...........,..
	defb 000h,02ch,011h,000h,000h,030h,011h,000h,000h,030h,011h,000h,000h,033h,011h,000h	; 6147  .,...0...0...3..
	defb 000h,033h,011h,000h,000h,034h,011h,000h,000h,033h,011h,000h,000h,02ah,011h,000h	; 6157  .3...4...3...*..
	defb 000h,02ah,011h,000h,000h,02eh,011h,000h,000h,02eh,011h,000h,000h,031h,011h,000h	; 6167  .*...........1..
	defb 000h,031h,011h,000h,000h,033h,011h,000h,000h,031h,011h,000h,000h,025h,011h,000h	; 6177  .1...3...1...%..
	defb 000h,025h,011h,000h,000h,029h,011h,000h,000h,029h,011h,000h,000h,02ch,011h,000h	; 6187  .%...)...)...,..
	defb 000h,02ch,011h,000h,000h,029h,011h,000h,000h,029h,011h,000h,000h,025h,011h,000h	; 6197  .,...)...)...%..
	defb 000h,025h,011h,000h,000h,029h,011h,000h,000h,029h,011h,000h,000h,02ch,011h,000h	; 61a7  .%...)...)...,..
	defb 000h,02ch,011h,000h,000h,029h,011h,000h,000h,029h,011h,000h,000h,0ffh,044h,060h	; 61b7  .,...)...)....D`
	defb 019h,011h,000h,000h,019h,011h,000h,000h,01dh,011h,000h,000h,01dh,011h,000h,000h	; 61c7  ................
	defb 020h,011h,000h,000h,020h,011h,000h,000h,022h,011h,000h,000h,022h,011h,000h,000h	; 61d7   ... ..."..."...
	defb 023h,011h,000h,000h,023h,011h,000h,000h,022h,011h,000h,000h,022h,011h,000h,000h	; 61e7  #...#..."..."...
	defb 020h,011h,000h,000h,020h,011h,000h,000h,01dh,011h,000h,000h,01dh,011h,000h,000h	; 61f7   ... ...........
	defb 019h,011h,000h,000h,019h,011h,000h,000h,01dh,011h,000h,000h,01dh,011h,000h,000h	; 6207  ................
	defb 020h,011h,000h,000h,020h,011h,000h,000h,022h,011h,000h,000h,022h,011h,000h,000h	; 6217   ... ..."..."...
	defb 023h,011h,000h,000h,023h,011h,000h,000h,022h,011h,000h,000h,022h,011h,000h,000h	; 6227  #...#..."..."...
	defb 020h,011h,000h,000h,020h,011h,000h,000h,01dh,011h,000h,000h,01dh,011h,000h,000h	; 6237   ... ...........
	defb 01eh,011h,000h,000h,01eh,011h,000h,000h,022h,011h,000h,000h,022h,011h,000h,000h	; 6247  ........"..."...
	defb 025h,011h,000h,000h,025h,011h,000h,000h,027h,011h,000h,000h,027h,011h,000h,000h	; 6257  %...%...'...'...
	defb 028h,011h,000h,000h,028h,011h,000h,000h,027h,011h,000h,000h,027h,011h,000h,000h	; 6267  (...(...'...'...
	defb 025h,011h,000h,000h,025h,011h,000h,000h,022h,011h,000h,000h,022h,011h,000h,000h	; 6277  %...%..."..."...
	defb 01eh,011h,000h,000h,01eh,011h,000h,000h,022h,011h,000h,000h,022h,011h,000h,000h	; 6287  ........"..."...
	defb 025h,011h,000h,000h,025h,011h,000h,000h,027h,011h,000h,000h,027h,011h,000h,000h	; 6297  %...%...'...'...
	defb 028h,011h,000h,000h,028h,011h,000h,000h,027h,011h,000h,000h,027h,011h,000h,000h	; 62a7  (...(...'...'...
	defb 025h,011h,000h,000h,025h,011h,000h,000h,022h,011h,000h,000h,022h,011h,000h,000h	; 62b7  %...%..."..."...
	defb 020h,011h,000h,000h,020h,011h,000h,000h,024h,011h,000h,000h,024h,011h,000h,000h	; 62c7   ... ...$...$...
	defb 027h,011h,000h,000h,027h,011h,000h,000h,028h,011h,000h,000h,027h,011h,000h,000h	; 62d7  '...'...(...'...
	defb 01eh,011h,000h,000h,01eh,011h,000h,000h,022h,011h,000h,000h,022h,011h,000h,000h	; 62e7  ........"..."...
	defb 025h,011h,000h,000h,025h,011h,000h,000h,027h,011h,000h,000h,025h,011h,000h,000h	; 62f7  %...%...'...%...
	defb 019h,011h,000h,000h,019h,011h,000h,000h,01dh,011h,000h,000h,01dh,011h,000h,000h	; 6307  ................
	defb 020h,011h,000h,000h,020h,011h,000h,000h,01dh,011h,000h,000h,01dh,011h,000h,000h	; 6317   ... ...........
	defb 019h,011h,000h,000h,019h,011h,000h,000h,01dh,011h,000h,000h,01dh,011h,000h,000h	; 6327  ................
	defb 020h,011h,000h,000h,020h,011h,000h,000h,01dh,011h,000h,000h,01dh,011h,000h,000h	; 6337   ... ...........
	defb 0ffh,0c7h,061h,003h,000h,088h,013h,00fh,057h,063h,010h,05eh,063h,00fh,091h,063h	; 6347  ..a.....Wc.^c..c
	defb 000h,004h,000h,004h,0ffh,069h,064h,022h,000h,022h,000h,022h,001h,022h,000h,022h	; 6357  .....id"."."."."
	defb 000h,022h,001h,022h,000h,022h,000h,022h,001h,022h,000h,022h,000h,022h,001h,022h	; 6367  ."."."."."."."."
	defb 000h,022h,000h,022h,001h,022h,000h,022h,000h,022h,001h,022h,000h,022h,000h,022h	; 6377  ."."."."."."."."
	defb 001h,022h,000h,022h,000h,022h,001h,0ffh,014h,067h,000h,004h,000h,004h,0ffh,029h	; 6387  ."."."...g.....)
	defb 068h	; 6397

; ----------------------------------------------------------------------
; DATOS musica_de_la_portada
;   0x6398..0x6842  (1194 bytes)
DATA_musica_de_la_portada:
	defb 003h,000h,088h,013h,00fh,0a5h,063h,010h,0a4h,064h,00fh,0d7h,067h,000h,004h,000h	; 6398  ......c..d..g...
	defb 004h,035h,012h,029h,001h,02eh,001h,035h,001h,030h,001h,02eh,001h,000h,001h,035h	; 63a8  .5.)...5.0.....5
	defb 001h,030h,001h,02eh,001h,000h,001h,035h,001h,030h,001h,02eh,001h,033h,001h,035h	; 63b8  .0.....5.0...3.5
	defb 001h,000h,001h,036h,014h,000h,001h,035h,012h,029h,001h,02eh,001h,035h,001h,030h	; 63c8  ...6...5.)...5.0
	defb 001h,02eh,001h,000h,001h,035h,001h,030h,001h,02eh,001h,000h,001h,035h,001h,030h	; 63d8  .....5.0.....5.0
	defb 001h,02eh,001h,033h,001h,031h,001h,000h,001h,030h,014h,000h,001h,032h,004h,000h	; 63e8  ...3.1...0...2..
	defb 001h,029h,001h,02eh,001h,032h,001h,035h,001h,038h,001h,000h,001h,036h,000h,035h	; 63f8  .)...2.5.8...6.5
	defb 000h,036h,004h,036h,004h,037h,004h,000h,001h,030h,001h,034h,001h,037h,001h,03ah	; 6408  .6.6.7...0.4.7.:
	defb 001h,03dh,001h,000h,001h,03ch,000h,03ah,000h,03ch,004h,03ch,004h,035h,002h,035h	; 6418  .=...<.:.<.<.5.5
	defb 002h,037h,001h,035h,002h,039h,012h,03ch,002h,03ah,001h,039h,002h,039h,001h,03ah	; 6428  .7.5.9.<.:.9.9.:
	defb 002h,037h,002h,032h,002h,037h,002h,039h,002h,03ah,001h,039h,012h,035h,001h,035h	; 6438  .7.2.7.9.:.9.5.5
	defb 001h,037h,002h,037h,002h,039h,001h,037h,002h,035h,012h,037h,002h,039h,002h,03ah	; 6448  .7.7.9.7.5.7.9.:
	defb 001h,03ah,001h,03ch,002h,037h,002h,03ch,002h,03ah,001h,039h,013h,000h,002h,000h	; 6458  .:.<.7.<.:.9....
	defb 001h,035h,002h,035h,002h,037h,001h,035h,002h,039h,012h,03ch,002h,03ah,001h,039h	; 6468  .5.5.7.5.9.<.:.9
	defb 002h,039h,001h,03ah,002h,037h,002h,032h,002h,037h,002h,039h,002h,03ah,001h,039h	; 6478  .9.:.7.2.7.9.:.9
	defb 012h,035h,001h,035h,001h,037h,002h,03ah,002h,03fh,001h,03eh,002h,03ch,012h,03ch	; 6488  .5.5.7.:.?.>.<.<
	defb 002h,03ah,001h,039h,012h,03ah,004h,03ah,004h,0ffh,0a5h,063h,022h,000h,022h,000h	; 6498  .:.9.:.:...c".".
	defb 022h,001h,022h,000h,022h,000h,022h,001h,022h,000h,022h,000h,022h,001h,022h,000h	; 64a8  ".".".".".".".".
	defb 022h,000h,022h,001h,022h,000h,022h,000h,022h,001h,022h,000h,022h,000h,022h,001h	; 64b8  ".".".".".".".".
	defb 022h,000h,022h,000h,022h,001h,022h,000h,022h,000h,022h,001h,022h,000h,022h,000h	; 64c8  ".".".".".".".".
	defb 022h,001h,022h,000h,022h,000h,022h,001h,022h,000h,022h,000h,022h,001h,022h,000h	; 64d8  ".".".".".".".".
	defb 022h,000h,022h,001h,022h,000h,022h,000h,022h,001h,022h,000h,022h,000h,022h,001h	; 64e8  ".".".".".".".".
	defb 022h,000h,022h,000h,022h,001h,022h,000h,022h,000h,022h,001h,023h,000h,023h,000h	; 64f8  ".".".".".".#.#.
	defb 023h,001h,023h,000h,023h,000h,023h,001h,023h,000h,023h,000h,023h,001h,023h,000h	; 6508  #.#.#.#.#.#.#.#.
	defb 023h,000h,023h,001h,023h,000h,023h,000h,023h,001h,023h,000h,023h,000h,023h,001h	; 6518  #.#.#.#.#.#.#.#.
	defb 023h,000h,023h,000h,023h,001h,023h,000h,023h,000h,023h,001h,022h,000h,022h,000h	; 6528  #.#.#.#.#.#.".".
	defb 022h,001h,022h,000h,022h,000h,022h,001h,022h,000h,022h,000h,022h,001h,022h,000h	; 6538  ".".".".".".".".
	defb 022h,000h,022h,001h,022h,000h,022h,000h,022h,001h,022h,000h,022h,000h,022h,001h	; 6548  ".".".".".".".".
	defb 022h,000h,022h,000h,022h,001h,022h,000h,022h,000h,022h,001h,01dh,000h,01dh,000h	; 6558  ".".".".".".....
	defb 01dh,001h,01dh,000h,01dh,000h,01dh,001h,01dh,000h,01dh,000h,01dh,001h,01dh,000h	; 6568  ................
	defb 01dh,000h,01dh,001h,01dh,000h,01dh,000h,01dh,001h,01dh,000h,01dh,000h,01dh,001h	; 6578  ................
	defb 01dh,000h,01dh,000h,01dh,001h,01dh,000h,01dh,000h,01dh,001h,022h,000h,022h,000h	; 6588  ............".".
	defb 022h,001h,022h,000h,022h,000h,022h,001h,022h,000h,022h,000h,022h,001h,022h,000h	; 6598  ".".".".".".".".
	defb 022h,000h,022h,001h,022h,000h,022h,000h,022h,001h,022h,000h,022h,000h,022h,001h	; 65a8  ".".".".".".".".
	defb 022h,000h,022h,000h,022h,001h,022h,000h,022h,000h,022h,001h,027h,000h,027h,000h	; 65b8  ".".".".".".'.'.
	defb 027h,001h,027h,000h,027h,000h,027h,001h,027h,000h,027h,000h,027h,001h,027h,000h	; 65c8  '.'.'.'.'.'.'.'.
	defb 027h,000h,027h,001h,025h,000h,025h,000h,025h,001h,025h,000h,025h,000h,025h,001h	; 65d8  '.'.%.%.%.%.%.%.
	defb 025h,000h,025h,000h,025h,001h,025h,000h,025h,000h,025h,001h,024h,000h,024h,000h	; 65e8  %.%.%.%.%.%.$.$.
	defb 024h,001h,024h,000h,024h,000h,024h,001h,024h,000h,024h,000h,024h,001h,024h,000h	; 65f8  $.$.$.$.$.$.$.$.
	defb 024h,000h,024h,001h,024h,000h,024h,000h,024h,001h,024h,000h,024h,000h,024h,001h	; 6608  $.$.$.$.$.$.$.$.
	defb 024h,000h,024h,000h,024h,001h,024h,000h,024h,000h,024h,001h,01dh,000h,01dh,000h	; 6618  $.$.$.$.$.$.....
	defb 01dh,001h,01dh,000h,01dh,000h,01dh,001h,01dh,000h,01dh,000h,01dh,001h,01dh,000h	; 6628  ................
	defb 01dh,000h,01dh,001h,01dh,000h,01dh,000h,01dh,001h,01dh,000h,01dh,000h,01dh,001h	; 6638  ................
	defb 01dh,000h,01dh,000h,01dh,001h,01dh,000h,01dh,000h,01dh,001h,022h,000h,022h,000h	; 6648  ............".".
	defb 022h,001h,022h,000h,022h,000h,022h,001h,022h,000h,022h,000h,022h,001h,022h,000h	; 6658  ".".".".".".".".
	defb 022h,000h,022h,001h,01dh,000h,01dh,000h,01dh,001h,01dh,000h,01dh,000h,01dh,001h	; 6668  ".".............
	defb 01dh,000h,01dh,000h,01dh,001h,01dh,000h,01dh,000h,01dh,001h,01fh,000h,01fh,000h	; 6678  ................
	defb 01fh,001h,01fh,000h,01fh,000h,01fh,001h,01fh,000h,01fh,000h,01fh,001h,01fh,000h	; 6688  ................
	defb 01fh,000h,01fh,001h,01ah,000h,01ah,000h,01ah,001h,01ah,000h,01ah,000h,01ah,001h	; 6698  ................
	defb 01ah,000h,01ah,000h,01ah,001h,01ah,000h,01ah,000h,01ah,001h,01bh,000h,01bh,000h	; 66a8  ................
	defb 01bh,001h,01bh,000h,01bh,000h,01bh,001h,01bh,000h,01bh,000h,01bh,001h,01bh,000h	; 66b8  ................
	defb 01bh,000h,01bh,001h,022h,000h,022h,000h,022h,001h,022h,000h,022h,000h,022h,001h	; 66c8  ....".".".".".".
	defb 022h,000h,022h,000h,022h,001h,022h,000h,022h,000h,022h,001h,024h,000h,024h,000h	; 66d8  ".".".".".".$.$.
	defb 024h,001h,024h,000h,024h,000h,024h,001h,024h,000h,024h,000h,024h,001h,024h,000h	; 66e8  $.$.$.$.$.$.$.$.
	defb 024h,000h,024h,001h,01dh,000h,01dh,000h,01dh,001h,01dh,000h,01dh,000h,01dh,001h	; 66f8  $.$.............
	defb 01dh,000h,01dh,000h,01dh,001h,01dh,000h,01dh,000h,01dh,001h,022h,000h,022h,000h	; 6708  ............".".
	defb 022h,001h,022h,000h,022h,000h,022h,001h,022h,000h,022h,000h,022h,001h,022h,000h	; 6718  ".".".".".".".".
	defb 022h,000h,022h,001h,01dh,000h,01dh,000h,01dh,001h,01dh,000h,01dh,000h,01dh,001h	; 6728  ".".............
	defb 01dh,000h,01dh,000h,01dh,001h,01dh,000h,01dh,000h,01dh,001h,01fh,000h,01fh,000h	; 6738  ................
	defb 01fh,001h,01fh,000h,01fh,000h,01fh,001h,01fh,000h,01fh,000h,01fh,001h,01fh,000h	; 6748  ................
	defb 01fh,000h,01fh,001h,01ah,000h,01ah,000h,01ah,001h,01ah,000h,01ah,000h,01ah,001h	; 6758  ................
	defb 01ah,000h,01ah,000h,01ah,001h,01ah,000h,01ah,000h,01ah,001h,01bh,000h,01bh,000h	; 6768  ................
	defb 01bh,001h,01bh,000h,01bh,000h,01bh,001h,01bh,000h,01bh,000h,01bh,001h,01bh,000h	; 6778  ................
	defb 01bh,000h,01bh,001h,01dh,000h,01dh,000h,01dh,001h,01dh,000h,01dh,000h,01dh,001h	; 6788  ................
	defb 01dh,000h,01dh,000h,01dh,001h,01dh,000h,01dh,000h,01dh,001h,022h,000h,022h,000h	; 6798  ............".".
	defb 022h,001h,022h,000h,022h,000h,022h,001h,022h,000h,022h,000h,022h,001h,022h,000h	; 67a8  ".".".".".".".".
	defb 022h,000h,022h,001h,022h,000h,022h,000h,022h,001h,022h,000h,022h,000h,022h,001h	; 67b8  ".".".".".".".".
	defb 022h,000h,022h,000h,022h,001h,022h,000h,022h,000h,022h,001h,0ffh,0a4h,064h,000h	; 67c8  "."."."."."...d.
	defb 004h,000h,004h,000h,004h,000h,004h,000h,004h,02fh,001h,031h,001h,000h,001h,033h	; 67d8  ........./.1...3
	defb 003h,000h,001h,000h,004h,000h,004h,000h,004h,03ah,001h,03ah,001h,000h,001h,039h	; 67e8  .........:.:...9
	defb 003h,000h,001h,000h,004h,000h,004h,000h,004h,000h,004h,000h,004h,000h,004h,03ah	; 67f8  ...............:
	defb 004h,039h,004h,026h,004h,024h,004h,026h,004h,029h,004h,02eh,004h,026h,004h,028h	; 6808  .9.&.$.&.)...&.(
	defb 004h,029h,001h,029h,001h,027h,001h,027h,001h,026h,001h,026h,001h,024h,001h,024h	; 6818  .).).'.'.&.&.$.$
	defb 001h,032h,004h,030h,004h,032h,004h,035h,004h,02eh,004h,02eh,003h,030h,003h,027h	; 6828  .2.0.2.5.....0.'
	defb 003h,026h,002h,024h,002h,026h,004h,0ffh,0d7h,067h	; 6838  .&.$.&...g

; ----------------------------------------------------------------------
; DATOS efectos: Diez: lo que importan, lo que duran y los registros
;   0x6842..0x68fe  (188 bytes)
DATA_efectos:
	defb 002h,006h,00ah,010h,007h,0dbh,004h,006h,002h,004h,040h,005h,000h,00bh,000h,00ch	; 6842  ..........@.....
	defb 018h,00dh,000h,0ffh,001h,006h,00ah,010h,007h,0dbh,004h,006h,01fh,004h,000h,005h	; 6852  ................
	defb 002h,00bh,000h,00ch,012h,00dh,000h,0ffh,001h,006h,00ah,010h,007h,0dbh,000h,006h	; 6862  ................
	defb 01fh,004h,000h,005h,002h,00bh,000h,00ch,012h,00dh,000h,0ffh,000h,000h,00ah,010h	; 6872  ................
	defb 007h,0dbh,004h,006h,01fh,004h,000h,005h,001h,00bh,000h,00ch,020h,00dh,000h,0ffh	; 6882  ............ ...
	defb 000h,000h,00ah,010h,007h,0dbh,000h,006h,01fh,00bh,000h,00ch,080h,004h,000h,005h	; 6892  ................
	defb 002h,00dh,000h,0ffh,000h,000h,00ah,010h,004h,000h,005h,004h,00bh,000h,00ch,008h	; 68a2  ................
	defb 007h,0dbh,020h,00dh,000h,0ffh,001h,006h,00ah,010h,007h,0dbh,020h,004h,000h,005h	; 68b2  .. ......... ...
	defb 001h,00bh,000h,00ch,008h,00dh,000h,0ffh,000h,000h,00ah,010h,004h,0c0h,005h,000h	; 68c2  ................
	defb 00bh,000h,00ch,014h,007h,0dbh,020h,00dh,00eh,0ffh,000h,000h,00ah,010h,004h,000h	; 68d2  ...... .........
	defb 005h,001h,00bh,000h,006h,018h,00ch,008h,007h,0dbh,000h,00dh,00fh,0ffh,000h,000h	; 68e2  ................
	defb 00ah,000h,0ffh,000h,000h,008h,000h,009h,000h,00ah,000h,0ffh	; 68f2  ............

; ======================================================================
; CODIGO 0x68fe..0x69c3  (197 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA BIOS Y EL VIDEO =====
; ----------------------------------------------------------------------
registro_del_video:
	jp 00047h		;68fe   ; BIOS WRTVDP - Writes data in the VDP-register
palanca:		; a, cual
	jp 000d5h		;6901   ; BIOS GTSTCK - Returns the joystick status
boton:		; a, cual
	jp 000d8h		;6904   ; BIOS GTTRIG - Returns current trigger status
hay_tecla:
	jp 0009ch		;6907   ; BIOS CHSNS - Tests the status of the keyboard buffer
espera_una_tecla:
	jp 0009fh		;690a   ; BIOS CHGET - One character input (waiting)
lee_el_estado:
	jp 0013eh		;690d   ; BIOS RDVDP - Reads VDP status register
fila_del_teclado:		; a, cual
	jp 00141h		;6910   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
abre_la_cinta:
	jp 000e1h		;6913   ; BIOS TAPION - Reads the header block after turning the cassette motor on
un_byte_de_la_cinta:
	jp 000e4h		;6916   ; BIOS TAPIN - Reads data from the tape
cierra_la_cinta:
	jp 000e7h		;6919   ; BIOS TAPIOF - Stops reading from the tape
abre_la_cinta_para_grabar:
	jp 000eah		;691c   ; BIOS TAPOON - Turns on the cassette motor and writes the header
graba_un_byte:
	jp 000edh		;691f   ; BIOS TAPOUT - Writes data on the tape
acaba_de_grabar:
	jp 000f0h		;6922   ; BIOS TAPOOF - Stops writing on the tape
motor_de_la_cinta:
	jp 000f3h		;6925   ; BIOS STMOTR - Sets the cassette motor action
del_video_a_la_RAM:
	di			;6928
	ld a,0ffh		;6929   ; FFh: si
	ld (0c115h),a		;692b   ; si se esta usando el video
	call 00059h		;692e   ; BIOS LDIRMV - Block transfers to memory from VRAM
	xor a			;6931
	ld (0c115h),a		;6932   ; si se esta usando el video
	ret			;6935
lee_el_video:
	di			;6936
	ld a,0ffh		;6937   ; FFh: si
	ld (0c115h),a		;6939   ; si se esta usando el video
	call 0004ah		;693c   ; BIOS RDVRM - Reads the content of VRAM
	push af			;693f
	xor a			;6940
	ld (0c115h),a		;6941   ; si se esta usando el video
	pop af			;6944
	ret			;6945
escribe_el_video:
	di			;6946
	push af			;6947
	ld a,0ffh		;6948   ; FFh: si
	ld (0c115h),a		;694a   ; si se esta usando el video
	pop af			;694d
	call 0004dh		;694e   ; BIOS WRTVRM - Writes data in VRAM
	xor a			;6951
	ld (0c115h),a		;6952   ; si se esta usando el video
	ret			;6955
apunta_al_video:
	di			;6956
	ld a,0ffh		;6957   ; FFh: si
	ld (0c115h),a		;6959   ; si se esta usando el video
	jp 00053h		;695c   ; BIOS SETWRT - Enables VDP to write
de_la_RAM_al_video:
	di			;695f
	ld a,b			;6960
	ld b,c			;6961
	inc a			;6962   ; de 256 en 256
	ex af,af'			;6963   ; lo guarda en los de repuesto
	ex de,hl			;6964
	call apunta_al_video		;6965
	ex de,hl			;6968
	di			;6969
	ld a,(00006h)		;696a   ; el puerto
	ld c,a			;696d
	ex af,af'			;696e   ; y lo recupera
	inc b			;696f
	dec b			;6970
	jr nz,manda_un_byte		;6971
	dec a			;6973
manda_un_byte:
	outi		;6974   ; de la memoria a la pantalla
	jp nz,manda_un_byte		;6976
	dec a			;6979
	jp nz,manda_un_byte		;697a
	ld (0c115h),a		;697d   ; si se esta usando el video
	ei			;6980
	ret			;6981
rellena_el_video_2:		; a, con que
	di			;6982
	push de			;6983
	ld d,a			;6984
	ld e,b			;6985
	ld b,c			;6986
	inc e			;6987   ; de 256 en 256
	call apunta_al_video		;6988
	di			;698b
	ld a,(00006h)		;698c   ; el puerto
	ld c,a			;698f
	inc b			;6990
	dec b			;6991
	jr nz,repite_el_byte		;6992
	dec e			;6994
repite_el_byte:
	out (c),d		;6995
	dec b			;6997
	jp nz,repite_el_byte		;6998
	dec e			;699b
	jp nz,repite_el_byte		;699c
	xor a			;699f
	ld (0c115h),a		;69a0   ; si se esta usando el video
	pop de			;69a3
	ei			;69a4
	ret			;69a5
lee_un_registro_del_sonido:
	out (0a0h),a		;69a6   ; que registro del sonido
	nop			;69a8   ; le da tiempo al chip de video
	nop			;69a9
	in a,(0a2h)		;69aa   ; lo lee
	ret			;69ac
escribe_un_registro_del_sonido:		; a, cual; e, que
	out (0a0h),a		;69ad   ; que registro del sonido
	ld a,e			;69af
	out (0a1h),a		;69b0   ; su valor
	ret			;69b2
palanca_en_bits:		; nadie la llama
	push hl			;69b3
	ld a,000h		;69b4
	call palanca		;69b6   ; a, cual
	ld hl,069c3h		;69b9
	ld c,a			;69bc
	ld b,000h		;69bd
	add hl,bc			;69bf
	ld b,(hl)			;69c0
	pop hl			;69c1
	ret			;69c2

; ----------------------------------------------------------------------
; DATOS de_palanca_a_bits_2: Las nueve posiciones
;   0x69c3..0x69cc  (9 bytes)
DATA_de_palanca_a_bits_2:
	defb 000h,008h,009h,001h,005h,004h,006h,002h,00ah	; 69c3  .........

; ======================================================================
; CODIGO 0x69cc..0x6cb8  (748 bytes)
; ======================================================================


caracteres_de_fabrica:
	ld hl,0c5d8h		;69cc   ; los dibujos de los caracteres
	ld de,0c5d9h		;69cf   ; los dibujos de los caracteres
	ld bc,007ffh		;69d2
	ld (hl),000h		;69d5   ; los dibujos de los caracteres
	ldir		;69d7   ; 2047 bytes
	ld hl,07bb8h		;69d9   ; los siete especiales
	ld de,0cd90h		;69dc   ; los dibujos de los siete caracteres especiales
	ld bc,00048h		;69df   ; nueve por ocho
	ldir		;69e2   ; 72 bytes
	ld hl,0cdd8h		;69e4   ; los colores de los caracteres
	ld de,0cdd9h		;69e7   ; los colores de los caracteres
	ld bc,007ffh		;69ea
	ld (hl),000h		;69ed   ; los colores de los caracteres
	ldir		;69ef   ; 2047 bytes
	ld hl,07c00h		;69f1   ; y sus colores
	ld de,0d590h		;69f4   ; los colores de los siete caracteres especiales
	ld bc,00048h		;69f7
	ldir		;69fa   ; 72 bytes
	ld hl,0ec18h		;69fc   ; unos ceros
	ld de,0ec19h		;69ff   ; unos ceros
	ld bc,0000fh		;6a02
	ld (hl),000h		;6a05   ; unos ceros
	ldir		;6a07   ; 15 bytes
	ld hl,0d5d8h		;6a09   ; la escena, casilla a casilla
	ld de,0d5d9h		;6a0c   ; la escena, casilla a casilla
	ld (hl),000h		;6a0f   ; la escena, casilla a casilla
	ld bc,00280h		;6a11
	ldir		;6a14   ; 640 bytes
	ld hl,0ec38h		;6a16   ; los colores del marco
	ld de,0ec39h		;6a19   ; los colores del marco
	ld bc,0000bh		;6a1c
	ld (hl),000h		;6a1f   ; los colores del marco
	ldir		;6a21   ; 11 bytes
	ld hl,0ec3fh		;6a23   ; los colores del marco
	ld (hl),00ch		;6a26   ; verde oscuro
	ld a,000h		;6a28   ; a cero
	ld (0ec44h),a		;6a2a   ; el color de fondo
	ld c,007h		;6a2d
	ld b,a			;6a2f
	call registro_del_video		;6a30
	ld hl,0ec45h		;6a33   ; el primer caracter de la escena
	ld (hl),0f7h		;6a36   ; de que caracter en adelante es cada cosa
	ld hl,0ec46h		;6a38   ; el caracter del rombo, que da energia
	ld (hl),0f8h		;6a3b   ; el rombo
	ld hl,0ec47h		;6a3d   ; el caracter de la cruz, que la quita
	ld (hl),0f9h		;6a40   ; la cruz
	ld hl,0ec48h		;6a42   ; desde que caracter es suelo
	ld (hl),0fah		;6a45   ; el suelo
	ld hl,0ec49h		;6a47   ; desde que caracter paran los disparos
	ld (hl),0fbh		;6a4a   ; lo que para los disparos
	ld hl,0ec4ah		;6a4c   ; desde que caracter se rompe con los disparos
	ld (hl),0fch		;6a4f   ; lo que se rompe
	ld ix,0ec4bh		;6a51   ; donde empiezan los dos, y su energia
	ld (ix+000h),018h		;6a55   ; el azul, a la izquierda
	ld (ix+001h),016h		;6a59
	ld (ix+002h),000h		;6a5d
	ld (ix+003h),0c8h		;6a61   ; con 200 de energia
	ld (ix+008h),0e8h		;6a65   ; el rojo, a la derecha
	ld (ix+009h),016h		;6a69
	ld (ix+00ah),000h		;6a6d
	ld (ix+00bh),0c8h		;6a71   ; con lo mismo
	ld ix,0c134h		;6a75   ; los sprites de los disparos
	ld (ix+000h),0c0h		;6a79
	ld (ix+004h),0c0h		;6a7d
	ret			;6a81
escribe_ahi:		; de, donde
	push bc			;6a82
	push de			;6a83
	ld b,a			;6a84
	jp mira_el_sitio		;6a85
escribe_un_letrero:		; hl, donde y que
	push bc			;6a88
	push de			;6a89
	ld b,000h		;6a8a
otro_sitio:
	ld e,(hl)			;6a8c
	inc hl			;6a8d
	ld d,(hl)			;6a8e
	inc hl			;6a8f
mira_el_sitio:
	ld a,d			;6a90
	and e			;6a91
	inc a			;6a92   ; FFFFh: se acabo
	jr z,a_la_pantalla_2		;6a93
una_letra:
	ld a,(hl)			;6a95
	inc hl			;6a96
	cp 0ffh		;6a97   ; otro sitio
	jr z,otro_sitio		;6a99
	cp 0feh		;6a9b   ; salta unas cuantas
	jr nz,pon_la_letra		;6a9d
	push bc			;6a9f
	ld c,(hl)			;6aa0
	inc hl			;6aa1
	ld b,000h		;6aa2
	ex de,hl			;6aa4
	add hl,bc			;6aa5
	ex de,hl			;6aa6
	pop bc			;6aa7
	jp una_letra		;6aa8
pon_la_letra:
	add a,b			;6aab
	ld (de),a			;6aac
	inc de			;6aad
	jp una_letra		;6aae
a_la_pantalla_2:
	push hl			;6ab1
	ld hl,0e8d8h		;6ab2   ; la pantalla entera, copiada
	ld de,01800h		;6ab5
	ld bc,00300h		;6ab8   ; entera, desde la copia
	call de_la_RAM_al_video		;6abb
	pop hl			;6abe
	pop de			;6abf
	pop bc			;6ac0
	ret			;6ac1

; ----------------------------------------------------------------------
; ===== TRAER LA ESCENA =====
; ----------------------------------------------------------------------
aplica_la_escena:
	push bc			;6ac2
	push de			;6ac3
	push hl			;6ac4
	ld hl,0d878h		;6ac5   ; donde salen los dos
	ld de,0ec4bh		;6ac8   ; donde empiezan los dos, y su energia
	ld bc,00010h		;6acb   ; donde salen los dos
	ldir		;6ace   ; 16 bytes
	ld a,(0d877h)		;6ad0   ; si la escena trae sus propios caracteres
	and a			;6ad3   ; usa los del cartucho
	jr z,trae_el_campo		;6ad4   ; usa los del cartucho
	ld hl,0d888h		;6ad6   ; que caracter hace de cada cosa
	ld a,(hl)			;6ad9   ; que caracter hace de cada cosa
	ld (0ec45h),a		;6ada   ; el primer caracter de la escena
	inc hl			;6add
	ld a,(hl)			;6ade
	ld (0ec46h),a		;6adf   ; el caracter del rombo, que da energia
	inc hl			;6ae2
	ld a,(hl)			;6ae3
	ld (0ec47h),a		;6ae4   ; el caracter de la cruz, que la quita
	inc hl			;6ae7
	ld a,(hl)			;6ae8
	ld (0ec48h),a		;6ae9   ; desde que caracter es suelo
	inc hl			;6aec
	ld a,(hl)			;6aed
	ld (0ec49h),a		;6aee   ; desde que caracter paran los disparos
	inc hl			;6af1
	ld a,(hl)			;6af2
	ld (0ec4ah),a		;6af3   ; desde que caracter se rompe con los disparos
	inc hl			;6af6
	ld a,(hl)			;6af7
	ld (0ec44h),a		;6af8   ; el color de fondo
	and 00fh		;6afb   ; el borde
	ld c,007h		;6afd
	ld b,a			;6aff
	call registro_del_video		;6b00
trae_el_campo:
	ld hl,0d898h		;6b03   ; la escena recien traida
	ld de,0d5d8h		;6b06   ; la escena, casilla a casilla
	ld bc,00280h		;6b09   ; veinte filas
	ldir		;6b0c   ; 640 bytes
	ld a,(0d877h)		;6b0e   ; si la escena trae sus propios caracteres
	and a			;6b11   ; usa los del cartucho
	jp z,escena_aplicada		;6b12   ; no trae caracteres
	ld de,0db18h		;6b15   ; los caracteres de la escena
	ld a,(0ec45h)		;6b18   ; el primer caracter de la escena
	ld l,a			;6b1b
	ld h,000h		;6b1c
	add hl,hl			;6b1e   ; por 8
	add hl,hl			;6b1f
	add hl,hl			;6b20
	ld bc,0c5d8h		;6b21   ; los dibujos de los caracteres
	add hl,bc			;6b24
	neg		;6b25   ; cuantos son
	ld b,000h		;6b27
	ld c,a			;6b29
	sla c		;6b2a   ; por 2
	rl b		;6b2c
	sla c		;6b2e   ; por 2
	rl b		;6b30
	sla c		;6b32   ; por 2
	rl b		;6b34
	push bc			;6b36
	push hl			;6b37
	ex de,hl			;6b38
	ldir		;6b39
	ex de,hl			;6b3b
	pop hl			;6b3c
	ld bc,00800h		;6b3d
	add hl,bc			;6b40
	pop bc			;6b41
	ex de,hl			;6b42
	ldir		;6b43   ; 2048 bytes
escena_aplicada:
	pop hl			;6b45
	pop de			;6b46
	pop bc			;6b47
	ret			;6b48
escena_de_la_cinta:		; sale en a si ha ido bien
	push bc			;6b49
	push de			;6b4a
	push hl			;6b4b
	ld a,001h		;6b4c
	call motor_de_la_cinta		;6b4e
	call abre_la_cinta		;6b51   ; busca el tono
	jp c,falla_la_cinta		;6b54   ; no hay
	ld hl,0d858h		;6b57   ; un hueco grande de trabajo
	ld b,020h		;6b5a   ; la cabecera
	ld d,000h		;6b5c
	ld e,000h		;6b5e   ; la cuenta, para comprobar
un_byte_de_la_cabecera:
	call un_byte_de_la_cinta_2		;6b60   ; de la cinta
	jr c,falla_la_cinta		;6b63
	ld (hl),a			;6b65
	inc hl			;6b66
	add a,d			;6b67   ; a la suma
	ld d,a			;6b68
	dec e			;6b69
	djnz un_byte_de_la_cabecera		;6b6a
	ld bc,00020h		;6b6c   ; lo que queda
	ld hl,(0d868h)		;6b6f   ; lo que ocupa la escena de la cinta
	and a			;6b72
	sbc hl,bc		;6b73
	ld c,l			;6b75
	ld b,h			;6b76
	ld hl,0d878h		;6b77   ; donde salen los dos
un_byte_de_la_escena:
	call un_byte_de_la_cinta_2		;6b7a   ; de la cinta
	jr c,falla_la_cinta		;6b7d
	ld (hl),a			;6b7f
	add a,d			;6b80   ; a la suma
	ld d,a			;6b81
	dec e			;6b82
	jr nz,quedan_mas		;6b83
	call un_byte_de_la_cinta_2		;6b85   ; cada 256, la suma
	jr c,falla_la_cinta		;6b88
	cp d			;6b8a   ; tiene que cuadrar
	jr nz,falla_la_cinta		;6b8b
quedan_mas:
	inc hl			;6b8d
	dec bc			;6b8e
	ld a,c			;6b8f
	or b			;6b90
	jr nz,un_byte_de_la_escena		;6b91
	call un_byte_de_la_cinta_2		;6b93   ; y otra al final
	cp d			;6b96   ; cuadra
	jr z,para_la_cinta		;6b97
falla_la_cinta:
	ld hl,06856h		;6b99   ; un ruido
	call efecto		;6b9c   ; hl, cual
	ld b,0ffh		;6b9f   ; ha ido mal
para_la_cinta:
	call cierra_la_cinta		;6ba1
	ld a,000h		;6ba4   ; el motor, parado
	call motor_de_la_cinta		;6ba6
	ld a,b			;6ba9
	pop hl			;6baa
	pop de			;6bab
	pop bc			;6bac
	ret			;6bad
un_byte_de_la_cinta_2:
	push bc			;6bae
	push de			;6baf
	push hl			;6bb0
	call un_byte_de_la_cinta		;6bb1   ; con acarreo, si falla
	pop hl			;6bb4
	pop de			;6bb5
	pop bc			;6bb6
	ret			;6bb7
trae_una_escena:		; a, cual
	push bc			;6bb8
	push de			;6bb9
	push hl			;6bba
	push ix		;6bbb
	cp 014h		;6bbd   ; son veinte
	jr c,de_donde		;6bbf
	xor a			;6bc1   ; si no, la primera
de_donde:
	push af			;6bc2
	cp 010h		;6bc3   ; las secretas, siempre del cartucho
	jr nc,del_cartucho		;6bc5
	ld a,(0c100h)		;6bc7   ; cuantas personas juegan: 0, ninguna; 1 o 2
	and a			;6bca   ; no juega nadie
	jr z,del_cartucho		;6bcb   ; tambien en la demostracion
	ld hl,0ec5bh		;6bcd   ; si las escenas vienen de la cinta
	inc (hl)			;6bd0   ; si las escenas vienen de la cinta
	dec (hl)			;6bd1   ; si las escenas vienen de la cinta
	jr z,del_cartucho		;6bd2
de_la_cinta:
	ld hl,06d0bh		;6bd4   ; LOADING
	ld de,018aah		;6bd7
	ld bc,0000ch		;6bda
	call de_la_RAM_al_video		;6bdd
	ld hl,018e7h		;6be0
	ld bc,00012h		;6be3
	ld a,000h		;6be6   ; borra lo de abajo
	call rellena_el_video_2		;6be8   ; a, con que
	call escena_de_la_cinta		;6beb   ; la trae
	and a			;6bee
	jr z,ponla		;6bef   ; ha ido bien
	ld hl,06d17h		;6bf1   ; LOAD ERROR
	ld de,018aah		;6bf4
	ld bc,0000ch		;6bf7
	call de_la_RAM_al_video		;6bfa
	ld hl,06d23h		;6bfd   ; NEXT LOAD (Y/N)
	ld de,018e7h		;6c00
	ld bc,00012h		;6c03
	call de_la_RAM_al_video		;6c06
si_o_no:
	ld a,005h		;6c09
	call fila_del_teclado		;6c0b   ; a, cual
	cp 0bfh		;6c0e   ; la Y: otra vez
	jr z,de_la_cinta		;6c10
	ld a,004h		;6c12
	call fila_del_teclado		;6c14   ; a, cual
	cp 0f7h		;6c17   ; la N
	jr nz,si_o_no		;6c19
	xor a			;6c1b   ; deja de usar la cinta
	ld (0ec5bh),a		;6c1c   ; si las escenas vienen de la cinta
del_cartucho:
	pop af			;6c1f
	push af			;6c20
	add a,a			;6c21   ; por 2
	ld c,a			;6c22
	ld b,000h		;6c23
	ld hl,06cb8h		;6c25   ; donde esta cada una
	add hl,bc			;6c28   ; el que toca
	ld e,(hl)			;6c29
	inc hl			;6c2a
	ld d,(hl)			;6c2b
	ex de,hl			;6c2c
	push hl			;6c2d
	pop ix		;6c2e
	ld de,0d858h		;6c30   ; un hueco grande de trabajo
	ld b,(ix+011h)		;6c33   ; lo que ocupa, byte alto
	ld c,(ix+010h)		;6c36   ; lo que ocupa, byte bajo
	ldir		;6c39
	ld hl,0d878h		;6c3b   ; donde salen los dos
	call descomprime		;6c3e   ; la descomprime
ponla:
	call caracteres_de_fabrica		;6c41   ; los caracteres de fabrica
	call aplica_la_escena		;6c44   ; y los suyos
	ld ix,06ce0h		;6c47   ; el rombo, la cruz y el marco
	call haz_las_ordenes		;6c4b   ; al video
	ld hl,0d5d8h		;6c4e   ; la escena, casilla a casilla
	ld de,0e958h		;6c51   ; el campo, casilla a casilla
	ld bc,00280h		;6c54
	ldir		;6c57   ; 640 bytes
	pop af			;6c59
	cp 010h		;6c5a   ; de la primera vuelta no cambia
	jr nc,traida		;6c5c
	ld a,(0c10fh)		;6c5e   ; la escena; con el bit 7, una de las secretas
	cp 010h		;6c61   ; de la segunda vuelta
	jr c,traida		;6c63
	ld a,(0ec47h)		;6c65   ; el caracter de la cruz, que la quita
	call pon_una_cosa_al_azar		;6c68   ; una cruz mas, al azar
	ld a,(0ec46h)		;6c6b   ; el caracter del rombo, que da energia
	call pon_una_cosa_al_azar		;6c6e   ; y un rombo
traida:
	pop ix		;6c71
	pop hl			;6c73
	pop de			;6c74
	pop bc			;6c75
	ret			;6c76
pon_una_cosa_al_azar:		; a, cual
	push af			;6c77
busca_un_sitio:
	call al_azar		;6c78   ; una columna
	sub 010h		;6c7b   ; lejos de los bordes
	cp 0e0h		;6c7d
	jr nc,busca_un_sitio		;6c7f
	add a,010h		;6c81
	ld d,a			;6c83
	call al_azar		;6c84   ; y una linea
	and 07fh		;6c87
	ld e,a			;6c89
	ld a,(0ec4bh)		;6c8a   ; donde empiezan los dos, y su energia
	sub 018h		;6c8d   ; lejos del azul
	jr nc,lejos_del_azul		;6c8f
	ld a,000h		;6c91
lejos_del_azul:
	sub d			;6c93
	jr nc,lejos_del_rojo		;6c94
	neg		;6c96   ; cambia de signo
	cp 030h		;6c98   ; a menos de 48 puntos, no
	jr c,busca_un_sitio		;6c9a
lejos_del_rojo:
	ld a,(0ec53h)		;6c9c   ; la columna donde empieza el rojo
	sub 018h		;6c9f
	jr nc,mide_con_el_rojo		;6ca1
	ld a,000h		;6ca3   ; por la izquierda
mide_con_el_rojo:
	sub d			;6ca5
	jr nc,esta_vacio		;6ca6
	neg		;6ca8   ; cambia de signo
	cp 030h		;6caa   ; a menos de 48 puntos, no
	jr c,busca_un_sitio		;6cac
esta_vacio:
	call que_hay_ahi		;6cae   ; d y e, columna y linea; sale en hl
	ld a,(hl)			;6cb1
	and a			;6cb2
	jr nz,busca_un_sitio		;6cb3   ; no
	pop af			;6cb5
	ld (hl),a			;6cb6
	ret			;6cb7

; ----------------------------------------------------------------------
; DATOS tabla_de_las_escenas: Dieciseis y las cuatro secretas
;   0x6cb8..0x6ce0  (40 bytes)
DATA_tabla_de_las_escenas:
	defb 0bdh,0bah,044h,0b8h,03ch,0b5h,0a1h,0b2h,0bah,0afh,0b2h,0adh,0dfh,0abh,088h,0a9h	; 6cb8  ..D.<...........
	defb 0a4h,0a4h,0e6h,0a1h,0feh,09eh,031h,09ch,07eh,099h,06ch,097h,058h,095h,096h,092h	; 6cc8  ......1.~.l.X...
	defb 074h,08fh,080h,08ch,0efh,087h,032h,08bh	; 6cd8  t.....2.

; ----------------------------------------------------------------------
; DATOS montaje_de_los_especiales: El rombo, la cruz y los del marco
;   0x6ce0..0x6d0b  (43 bytes)
DATA_montaje_de_los_especiales:
	defb 002h,0d8h,0c8h,000h,003h,000h,005h,002h,0d8h,0c5h,000h,008h,000h,008h,002h,0d8h	; 6ce0  ................
	defb 0c5h,000h,010h,000h,008h,002h,0d8h,0d0h,000h,023h,000h,005h,002h,0d8h,0cdh,000h	; 6cf0  .........#......
	defb 028h,000h,008h,002h,0d8h,0cdh,000h,030h,000h,008h,000h	; 6d00  (......0...

; ----------------------------------------------------------------------
; DATOS textos_de_la_cinta: LOADING y LOAD ERROR NEXT LOAD (Y/N)
;   0x6d0b..0x6d35  (42 bytes)
DATA_textos_de_la_cinta:
	defb 000h,040h,00ch,00fh,001h,004h,009h,00eh,007h,040h,000h,000h,040h,00ch,00fh,001h	; 6d0b  .@.......@..@...
	defb 004h,040h,005h,012h,012h,00fh,012h,040h,040h,00eh,005h,018h,014h,040h,00ch,00fh	; 6d1b  .@.....@@....@..
	defb 001h,004h,040h,02fh,01bh,019h,02eh,00eh,01ch,040h	; 6d2b  ..@/.....@

; ======================================================================
; CODIGO 0x6d35..0x737d  (1608 bytes)
; ======================================================================


descomprime:		; hl, lo que ocupa abierto, lo que ocupa cerrado y el resto
	push bc			;6d35
	push de			;6d36
	push hl			;6d37
	push hl			;6d38
	ld c,(hl)			;6d39
	inc hl			;6d3a
	ld b,(hl)			;6d3b
	inc hl			;6d3c
	ld a,c			;6d3d
	and 080h		;6d3e   ; mas de 128 bytes
	ld e,b			;6d40
	add a,a			;6d41   ; por 2
	rl e		;6d42   ; cuantas tiradas caben
	rla			;6d44
	ld d,a			;6d45
	inc de			;6d46
	ex de,hl			;6d47
	add hl,bc			;6d48
	ex de,hl			;6d49
	ld c,(hl)			;6d4a   ; lo que ocupa cerrado
	inc hl			;6d4b
	ld b,(hl)			;6d4c
	inc hl			;6d4d
	dec bc			;6d4e   ; sin contar la cabecera
	dec bc			;6d4f
	dec bc			;6d50
	dec bc			;6d51
	ex de,hl			;6d52
	and a			;6d53
	sbc hl,bc		;6d54   ; lo sube al final, para no pisarse
	add hl,de			;6d56
	ex de,hl			;6d57
	push de			;6d58
	ex de,hl			;6d59
	add hl,bc			;6d5a   ; el final
	dec hl			;6d5b
	ex de,hl			;6d5c
	add hl,bc			;6d5d
	dec hl			;6d5e
	push bc			;6d5f
	lddr		;6d60   ; de atras adelante
	pop bc			;6d62
	pop hl			;6d63
	pop de			;6d64
una_tirada:
	ld a,(hl)			;6d65
	inc hl			;6d66
	dec bc			;6d67
	cp 080h		;6d68   ; una repeticion
	jr nc,repetido		;6d6a
	inc a			;6d6c
tal_cual:
	ex af,af'			;6d6d   ; lo guarda en los de repuesto
	ld a,(hl)			;6d6e
	inc hl			;6d6f
	dec bc			;6d70
	ld (de),a			;6d71
	inc de			;6d72
	ex af,af'			;6d73   ; y lo recupera
	dec a			;6d74
	jr nz,tal_cual		;6d75
	jp quedan_tiradas		;6d77
repetido:
	and 07fh		;6d7a   ; cuantas veces
	inc a			;6d7c
	ex af,af'			;6d7d   ; y lo recupera
	ld a,(hl)			;6d7e
	inc hl			;6d7f
	dec bc			;6d80
	ex af,af'			;6d81   ; y lo recupera
repitelo:
	ex af,af'			;6d82   ; y lo recupera
	ld (de),a			;6d83
	inc de			;6d84
	ex af,af'			;6d85   ; y lo recupera
	dec a			;6d86
	jr nz,repitelo		;6d87
quedan_tiradas:
	bit 7,b		;6d89
	jr nz,descomprimido		;6d8b
	ld a,b			;6d8d
	or c			;6d8e   ; queda algo
	jp nz,una_tirada		;6d8f
	jp descomprimido		;6d92
descomprimido:
	pop hl			;6d95
	pop de			;6d96
	pop bc			;6d97
	ret			;6d98
sprites_sueltos:
	ld hl,08484h		;6d99   ; sprites comprimidos
	ld de,0d858h		;6d9c   ; un hueco grande de trabajo
	ld bc,(08486h)		;6d9f
	ldir		;6da3
	ld hl,0d858h		;6da5   ; un hueco grande de trabajo
	call descomprime		;6da8   ; hl, lo que ocupa abierto, lo que ocupa cerrado y el resto
	ld hl,0d858h		;6dab   ; un hueco grande de trabajo
	ld de,03a00h		;6dae
	ld bc,005a0h		;6db1   ; cuarenta y cinco
	call de_la_RAM_al_video		;6db4
	ret			;6db7
dibujos_de_los_robots:
	ld hl,07dedh		;6db8
	ld de,0d858h		;6dbb   ; un hueco grande de trabajo
	ld bc,(07defh)		;6dbe
	ldir		;6dc2   ; 1440 bytes
	ld hl,0d858h		;6dc4   ; un hueco grande de trabajo
	call descomprime		;6dc7   ; hl, lo que ocupa abierto, lo que ocupa cerrado y el resto
	ret			;6dca

; ----------------------------------------------------------------------
; ===== EL ROTULO Y EL MARCADOR =====
; ----------------------------------------------------------------------
agranda:		; al doble, a lo ancho y a lo alto
	push bc			;6dcb
	push de			;6dcc
	push hl			;6dcd
	push ix		;6dce
	ld e,b			;6dd0
	ld d,000h		;6dd1
	ex de,hl			;6dd3
	dec l			;6dd4   ; la ultima letra de la fila
	add hl,hl			;6dd5   ; ocho bytes por letra
	add hl,hl			;6dd6
	add hl,hl			;6dd7
	ex de,hl			;6dd8
una_linea_de_letras:
	push de			;6dd9
	push hl			;6dda
	push ix		;6ddb
	ld a,b			;6ddd
una_letra_2:
	ld d,(hl)			;6dde
	call dobla_los_puntos		;6ddf   ; al doble de ancho
	ld (ix+000h),d		;6de2   ; la letra, arriba a la izquierda
	ld (ix+001h),d		;6de5   ; arriba a la derecha
	ld (ix+008h),e		;6de8   ; abajo a la izquierda
	ld (ix+009h),e		;6deb   ; abajo a la derecha
	ld de,00008h		;6dee
	add hl,de			;6df1
	add ix,de		;6df2   ; la siguiente
	add ix,de		;6df4   ; la siguiente
	dec a			;6df6
	jr nz,una_letra_2		;6df7
	pop ix		;6df9
	pop hl			;6dfb
	pop de			;6dfc
	inc hl			;6dfd
	inc ix		;6dfe
	inc ix		;6e00
	dec c			;6e02
	jr z,agrandado		;6e03
	ld a,c			;6e05
	and 003h		;6e06   ; cada cuatro
	jr nz,una_linea_de_letras		;6e08
	push de			;6e0a
	add ix,de		;6e0b   ; la siguiente
	add ix,de		;6e0d   ; la siguiente
	ld de,00008h		;6e0f
	add ix,de		;6e12   ; la siguiente
	pop de			;6e14
	bit 2,c		;6e15   ; media fila
	jr nz,una_linea_de_letras		;6e17
	add hl,de			;6e19
	jp una_linea_de_letras		;6e1a
agrandado:
	pop ix		;6e1d
	pop hl			;6e1f
	pop de			;6e20
	pop bc			;6e21
	ret			;6e22
dobla_los_puntos:
	push af			;6e23
	push bc			;6e24
	ld a,d			;6e25
	ld b,008h		;6e26   ; ocho puntos
un_punto:
	sla e		;6e28   ; DE por 4
	rl d		;6e2a
	sla e		;6e2c
	rl d		;6e2e
	rlca			;6e30   ; los bits altos, abajo
	jr nc,otro_punto		;6e31
	set 0,e		;6e33   ; dos en vez de uno
	set 1,e		;6e35
otro_punto:
	djnz un_punto		;6e37
	pop bc			;6e39
	pop af			;6e3a
	ret			;6e3b
pinta_el_brillo:
	push bc			;6e3c
	push de			;6e3d
	push hl			;6e3e
	push ix		;6e3f
	push de			;6e41
	exx			;6e42
	pop de			;6e43
	ld c,e			;6e44
	exx			;6e45
	ld e,d			;6e46
	ld d,000h		;6e47   ; cuantas letras
	ex de,hl			;6e49
	dec l			;6e4a
	add hl,hl			;6e4b   ; ocho bytes por letra
	add hl,hl			;6e4c
	add hl,hl			;6e4d
	ex de,hl			;6e4e
una_columna_de_brillo:
	push de			;6e4f
	push hl			;6e50
	exx			;6e51
	ld a,d			;6e52
	exx			;6e53
	ld c,(ix+000h)		;6e54
	ld de,00008h		;6e57   ; la letra de al lado
una_casilla_de_brillo:
	ld (hl),c			;6e5a
	add hl,de			;6e5b   ; la letra de al lado
	dec a			;6e5c
	jr nz,una_casilla_de_brillo		;6e5d
	pop hl			;6e5f
	pop de			;6e60
	inc hl			;6e61
	exx			;6e62
	dec c			;6e63
	jr nz,otra_linea_de_brillo		;6e64
	inc ix		;6e66
	ld c,e			;6e68   ; cada cuantas lineas cambia
otra_linea_de_brillo:
	exx			;6e69
	dec b			;6e6a
	jr z,brillo_pintado		;6e6b
	ld a,b			;6e6d
	ld a,b			;6e6e
	and 007h		;6e6f   ; ocho lineas
	jr nz,una_columna_de_brillo		;6e71
	add hl,de			;6e73
	jp una_columna_de_brillo		;6e74
brillo_pintado:
	pop ix		;6e77
	pop hl			;6e79
	pop de			;6e7a
	pop bc			;6e7b
	ret			;6e7c
pinta_el_marcador:
	ld c,001h		;6e7d
	ld b,0a2h		;6e7f   ; la pantalla, apagada
	call registro_del_video		;6e81
	call dibuja_los_de_arriba		;6e84   ; los dos de arriba
	ld a,0c0h		;6e87   ; sin disparos
	ld (0c134h),a		;6e89   ; los sprites de los disparos
	ld (0c138h),a		;6e8c   ; los sprites de los disparos
	ld a,(0ec44h)		;6e8f   ; el color de fondo
	ld b,a			;6e92
	ld b,001h		;6e93
	ld c,007h		;6e95
	call registro_del_video		;6e97
	ld ix,075f2h		;6e9a   ; el marco
	call haz_las_ordenes		;6e9e   ; ix, una lista: que, a donde, cuanto y de donde
	ld hl,07908h		;6ea1   ; las letras de WARROID
	ld bc,00608h		;6ea4
	ld ix,0d858h		;6ea7   ; un hueco grande de trabajo
	call agranda		;6eab   ; al doble
	ld hl,0d858h		;6eae   ; un hueco grande de trabajo
	ld de,00240h		;6eb1
	ld bc,000c0h		;6eb4
	call de_la_RAM_al_video		;6eb7
	ld hl,0767eh		;6eba   ; los letreros
	call escribe_un_letrero		;6ebd   ; hl, donde y que
	xor a			;6ec0
	ld (0c2cbh),a		;6ec1   ; si los sprites no deben mandarse
	ld c,001h		;6ec4
	ld b,0e2h		;6ec6   ; la pantalla, encendida
	call registro_del_video		;6ec8
	ret			;6ecb
brillo_de_entrada:
	ld hl,068cah		;6ecc   ; el sonido
	call efecto		;6ecf   ; hl, cual
	ld a,000h		;6ed2
una_pasada_de_brillo:
	push af			;6ed4
quita_24:
	sub 018h		;6ed5
	jr nc,quita_24		;6ed7
	add a,018h		;6ed9   ; lo que sobra
	ld e,a			;6edb
	ld d,000h		;6edc
	ld ix,07938h		;6ede   ; los colores
	add ix,de		;6ee2   ; la siguiente
	ld hl,0d858h		;6ee4   ; un hueco grande de trabajo
	ld d,00ch		;6ee7
	ld b,010h		;6ee9
	ld e,001h		;6eeb
	call pinta_el_brillo		;6eed   ; en las letras
	ld de,02240h		;6ef0
	ld bc,000c0h		;6ef3
	call de_la_RAM_al_video		;6ef6
	ld hl,00800h		;6ef9   ; una espera
	call espera		;6efc   ; hl, cuanto
	pop af			;6eff
	inc a			;6f00
	cp 023h		;6f01   ; treinta y cinco pasos
	jr nz,una_pasada_de_brillo		;6f03
	ld hl,068f0h		;6f05   ; corta el sonido
	call efecto		;6f08   ; hl, cual
	ret			;6f0b

; ----------------------------------------------------------------------
; ===== LA PORTADA =====
; ----------------------------------------------------------------------
portada:
	ld a,(0c2a9h)		;6f0c   ; los ocho sprites de los de arriba
	push af			;6f0f
	ld a,0d0h		;6f10   ; los de arriba, fuera
	ld (0c2a9h),a		;6f12   ; los ocho sprites de los de arriba
	ld a,0ffh		;6f15   ; FFh: si
	ld (0c2cbh),a		;6f17   ; si los sprites no deben mandarse
	ld hl,06398h		;6f1a   ; la musica
	call empieza_la_musica		;6f1d   ; hl, cual
monta_la_portada:
	ld hl,0c5c7h		;6f20   ; las vueltas que ha dado la musica
	ld (hl),000h		;6f23   ; las vueltas que ha dado la musica
	ld c,001h		;6f25
	ld b,0a2h		;6f27   ; la pantalla, apagada
	call registro_del_video		;6f29
	ld c,007h		;6f2c
	ld b,001h		;6f2e   ; fondo negro
	call registro_del_video		;6f30
	ld hl,07908h		;6f33
	ld de,0d858h		;6f36   ; un hueco grande de trabajo
	ld bc,00030h		;6f39
	ldir		;6f3c   ; 48 bytes
	ld hl,0d858h		;6f3e   ; un hueco grande de trabajo
	ld ix,0d888h		;6f41   ; que caracter hace de cada cosa
	ld bc,00608h		;6f45
	call agranda		;6f48   ; las letras, al doble
	ld hl,0d888h		;6f4b   ; que caracter hace de cada cosa
	ld ix,0d948h		;6f4e   ; la escena recien traida
	ld bc,00c10h		;6f52
	call agranda		;6f55   ; y otra vez al doble
	ld ix,076ddh		;6f58   ; lo demas
	call haz_las_ordenes		;6f5c   ; ix, una lista: que, a donde, cuanto y de donde
	ld c,001h		;6f5f
	ld b,0e2h		;6f61   ; la pantalla, encendida
	call registro_del_video		;6f63
	ld a,001h		;6f66   ; un momento
	call espera_larga		;6f68   ; a, cuantas
	ld hl,07799h		;6f6b   ; la marca de ASCII
	call haz_las_ordenes		;6f6e   ; ix, una lista: que, a donde, cuanto y de donde
	ld a,001h		;6f71
	call espera_larga		;6f73   ; a, cuantas
	ld hl,077a7h		;6f76   ; y la de Yellow Horn
	call haz_las_ordenes		;6f79   ; ix, una lista: que, a donde, cuanto y de donde
	ld a,001h		;6f7c
	call espera_larga		;6f7e   ; a, cuantas
	ld hl,077b5h		;6f81   ; los textos
	call escribe_un_letrero		;6f84   ; hl, donde y que
	ld hl,0782ah		;6f87   ; 1 MAN
	ld a,(0c100h)		;6f8a   ; cuantas personas juegan: 0, ninguna; 1 o 2
	cp 001h		;6f8d
	jr z,escribe_cuantos		;6f8f
	ld hl,0783dh		;6f91   ; 2 MEN
escribe_cuantos:
	call escribe_un_letrero		;6f94   ; hl, donde y que
	ld hl,(0c107h)		;6f97   ; el record
	ld a,(0c109h)		;6f9a   ; el record, lo que pasa de 50000
	ld de,01832h		;6f9d
	call escribe_los_puntos		;6fa0   ; el record
	ld hl,01832h		;6fa3
	ld de,0e90ah		;6fa6   ; los puntos, en la copia
	ld bc,00006h		;6fa9
	call del_video_a_la_RAM		;6fac
vuelta_de_la_portada:
	ld a,(0c5c7h)		;6faf   ; las vueltas que ha dado la musica
	and a			;6fb2   ; aun no ha dado la vuelta
	jr z,mueve_el_brillo		;6fb3   ; la musica no ha acabado
	call silencio		;6fb5   ; silencio
	pop af			;6fb8
	ld (0c2a9h),a		;6fb9   ; los ocho sprites de los de arriba
	call pinta_el_marcador		;6fbc
	ld hl,07850h		;6fbf   ; DEMO
	call escribe_un_letrero		;6fc2   ; hl, donde y que
	ld hl,0c100h		;6fc5   ; cuantas personas juegan: 0, ninguna; 1 o 2
	ld a,(hl)			;6fc8   ; cuantas personas juegan: 0, ninguna; 1 o 2
	push af			;6fc9
	ld (hl),000h		;6fca   ; cuantas personas juegan: 0, ninguna; 1 o 2
	ld a,(0ec60h)		;6fcc   ; que escena de la demostracion toca
	inc a			;6fcf
	and 003h		;6fd0   ; cuatro escenas
	ld (0ec60h),a		;6fd2   ; que escena de la demostracion toca
	ld c,a			;6fd5
	ld b,000h		;6fd6
	ld hl,07385h		;6fd8   ; cuales
	add hl,bc			;6fdb   ; el que toca
	ld a,(hl)			;6fdc
	call trae_una_escena		;6fdd   ; a, cual
	call mete_la_escena		;6fe0
	call brillo_de_entrada		;6fe3
	call aplica_los_ajustes		;6fe6   ; con los ajustes de fabrica
	ld hl,06037h		;6fe9
	call empieza_la_musica		;6fec   ; hl, cual
	call empieza_el_azar		;6fef
	ld a,003h		;6ff2   ; los dos, listos
	ld (0c112h),a		;6ff4   ; lo listo que es el ordenador, de 0 a 3
	call combate		;6ff7   ; un combate
	call silencio		;6ffa
	pop af			;6ffd
	ld (0c100h),a		;6ffe   ; cuantas personas juegan: 0, ninguna; 1 o 2
	jp portada		;7001
mueve_el_brillo:
	ld a,(0ec5ch)		;7004   ; por donde va el brillo del rotulo
	inc a			;7007
	cp 018h		;7008   ; veinticuatro pasos
	jr c,pinta_la_portada		;700a
	ld a,000h		;700c   ; a cero
pinta_la_portada:
	ld (0ec5ch),a		;700e   ; por donde va el brillo del rotulo
	ld c,a			;7011
	ld b,000h		;7012
	ld ix,07938h		;7014
	add ix,bc		;7018
	ld hl,0d858h		;701a   ; un hueco grande de trabajo
	ld d,018h		;701d
	ld b,020h		;701f
	ld e,002h		;7021
	call pinta_el_brillo		;7023   ; en las letras
	ld de,024f0h		;7026
	ld bc,00300h		;7029
	call de_la_RAM_al_video		;702c
	ld hl,00800h		;702f   ; una espera
	call espera		;7032   ; hl, cuanto
	ld a,000h		;7035
	call palanca		;7037   ; las flechas
	and a			;703a
	jr nz,uno_o_dos		;703b
	ld a,001h		;703d
	call palanca		;703f   ; o la palanca
uno_o_dos:
	ld hl,0c100h		;7042   ; cuantas personas juegan: 0, ninguna; 1 o 2
	cp 003h		;7045   ; a la derecha
	jr nz,a_la_izquierda_3		;7047
	ld (hl),002h		;7049   ; dos
	ld hl,0783dh		;704b
	call escribe_un_letrero		;704e   ; hl, donde y que
	jr mira_las_teclas		;7051
a_la_izquierda_3:
	cp 007h		;7053   ; a la izquierda
	jr nz,mira_las_teclas		;7055
	ld (hl),001h		;7057   ; uno
	ld hl,0782ah		;7059
	call escribe_un_letrero		;705c   ; hl, donde y que
mira_las_teclas:
	ld a,007h		;705f
	call fila_del_teclado		;7061   ; a, cual
	bit 0,a		;7064   ; F4: a jugar
	jr nz,mira_ESC		;7066
	call silencio		;7068
	jp a_jugar		;706b
mira_ESC:
	bit 2,a		;706e   ; ESC
	jr nz,mira_el_boton		;7070
	call ajustes		;7072   ; los ajustes
	jp monta_la_portada		;7075
mira_el_boton:
	call algun_boton		;7078   ; cualquiera
	jp z,vuelta_de_la_portada		;707b
	call silencio		;707e
a_jugar:
	pop af			;7081
	ld (0c2a9h),a		;7082   ; los ocho sprites de los de arriba
	ret			;7085
algun_boton:
	push de			;7086
	ld a,004h		;7087   ; los cinco
un_boton:
	ld d,a			;7089
	call boton		;708a   ; a, cual
	and a			;708d
	jr nz,mirados		;708e
	ld a,d			;7090
	sub 001h		;7091
	jr nc,un_boton		;7093
	xor a			;7095
mirados:
	pop de			;7096
	ret			;7097

; ----------------------------------------------------------------------
; ===== LOS AJUSTES =====
; ----------------------------------------------------------------------
ajustes:		; SET PARAMETERS
	call dibujos_de_los_robots		;7098
	call pon_a_los_dos		;709b
	ld ix,0c585h		;709e   ; el azul: la columna
	ld (ix+000h),040h		;70a2   ; los dos, arriba
	ld (ix+001h),0f5h		;70a6   ; su linea
	ld (ix+002h),003h		;70aa   ; a donde apunta; los bits 6 y 7, si anda
	ld (ix+020h),0c0h		;70ae   ; cada uno a su lado
	ld (ix+021h),0f5h		;70b2   ; el rojo: su linea
	ld (ix+022h),01dh		;70b6   ; el rojo: a donde apunta; los bits 6 y 7, si anda
	ld a,007h		;70ba   ; los cursores, en RETURN
	ld (0ec5dh),a		;70bc   ; en que linea esta el cursor del azul
	ld (0ec5eh),a		;70bf   ; en que linea esta el cursor del rojo
	ld hl,0ec5fh		;70c2   ; lo que falta para leer las palancas
	ld (hl),001h		;70c5   ; que se lean ya las palancas
	ld iy,0c577h		;70c7   ; los ajustes del azul: salto, paso, rayo, patada y tres colores
	ld b,002h		;70cb   ; los dos
colores_de_uno:
	ld a,(iy+005h)		;70cd   ; el color de la otra
	rlca			;70d0   ; los bits altos, abajo
	rlca			;70d1
	rlca			;70d2
	rlca			;70d3
	or (iy+004h)		;70d4   ; el color de una parte
	ld (ix+008h),a		;70d7   ; sus dos colores
	ld a,(iy+006h)		;70da   ; el color del fusil
	ld (ix+009h),a		;70dd   ; el color de su fusil
	ld de,00020h		;70e0   ; 32 bytes cada uno
	add ix,de		;70e3   ; la siguiente
	ld de,00007h		;70e5
	add iy,de		;70e8
	djnz colores_de_uno		;70ea
	ld c,001h		;70ec
	ld b,0a2h		;70ee   ; la pantalla, apagada
	call registro_del_video		;70f0
	ld ix,0785dh		;70f3
	call haz_las_ordenes		;70f7   ; ix, una lista: que, a donde, cuanto y de donde
	ld hl,07870h		;70fa   ; los nombres
	call escribe_un_letrero		;70fd   ; hl, donde y que
	ld de,0e0d8h		;7100   ; un hueco para montar los ajustes
	ld a,010h		;7103   ; dieciseis cuadros de color
un_cuadro:
	ld hl,0737dh		;7105
	ld bc,00008h		;7108
	ldir		;710b   ; 8 bytes
	dec a			;710d
	jr nz,un_cuadro		;710e
	ld a,0e0h		;7110
	ld c,010h		;7112   ; los dieciseis colores
un_color:
	ld b,008h		;7114   ; ocho lineas
una_linea:
	ld (de),a			;7116
	inc de			;7117
	djnz una_linea		;7118
	inc a			;711a
	dec c			;711b
	jr nz,un_color		;711c
	ld hl,0e0d8h		;711e   ; un hueco para montar los ajustes
	ld de,01380h		;7121
	ld bc,00080h		;7124
	call de_la_RAM_al_video		;7127
	ld hl,0e158h		;712a   ; un hueco para montar los ajustes
	ld de,03380h		;712d
	ld bc,00080h		;7130
	call de_la_RAM_al_video		;7133
	ld ix,0c577h		;7136   ; los ajustes del azul: salto, paso, rayo, patada y tres colores
	ld a,000h		;713a
	ld b,(ix+000h)		;713c   ; el salto
	ld hl,018c8h		;713f
	call pinta_una_barra		;7142   ; el salto
	ld a,001h		;7145
	ld b,(ix+007h)		;7147   ; el salto del rojo
	call pinta_una_barra		;714a   ; y el del rojo
	inc ix		;714d
	ld a,000h		;714f
	ld b,(ix+000h)		;7151   ; el salto
	ld c,001h		;7154
	ld hl,01908h		;7156
	call pinta_una_barra		;7159   ; el paso
	ld a,001h		;715c
	ld b,(ix+007h)		;715e   ; el salto del rojo
	call pinta_una_barra		;7161   ; y el del rojo
	inc ix		;7164
	ld a,000h		;7166
	ld b,(ix+000h)		;7168   ; el salto
	ld hl,01949h		;716b
	call pinta_una_barra		;716e   ; el rayo
	ld a,001h		;7171
	ld b,(ix+007h)		;7173   ; el salto del rojo
	call pinta_una_barra		;7176   ; y el del rojo
	inc ix		;7179
	ld a,000h		;717b
	ld b,(ix+000h)		;717d   ; el salto
	ld hl,01989h		;7180
	call pinta_una_barra		;7183   ; la patada
	ld a,001h		;7186
	ld b,(ix+007h)		;7188   ; el salto del rojo
	call pinta_una_barra		;718b   ; y la del rojo
	inc ix		;718e
	ld a,000h		;7190
	ld b,(ix+000h)		;7192   ; el salto
	ld hl,01a09h		;7195
	call pinta_un_color		;7198   ; un color
	ld a,001h		;719b
	ld b,(ix+007h)		;719d   ; el salto del rojo
	call pinta_un_color		;71a0   ; y el del rojo
	inc ix		;71a3
	ld a,000h		;71a5
	ld b,(ix+000h)		;71a7   ; el salto
	ld hl,01a49h		;71aa
	call pinta_un_color		;71ad   ; el otro
	ld a,001h		;71b0
	ld b,(ix+007h)		;71b2   ; el salto del rojo
	call pinta_un_color		;71b5   ; y el del rojo
	inc ix		;71b8
	ld a,000h		;71ba
	ld b,(ix+000h)		;71bc   ; el salto
	ld hl,01a89h		;71bf
	call pinta_un_color		;71c2   ; el del fusil
	ld a,001h		;71c5
	ld b,(ix+007h)		;71c7   ; el salto del rojo
	call pinta_un_color		;71ca   ; y el del rojo
	ld a,(0ec5bh)		;71cd   ; si las escenas vienen de la cinta
	and a			;71d0   ; las del cartucho
	jr z,enciende_la_pantalla		;71d1
	ld hl,0738fh		;71d3   ; (TAPE)
	ld de,0186dh		;71d6
	ld bc,00006h		;71d9
	call de_la_RAM_al_video		;71dc
enciende_la_pantalla:
	ld c,001h		;71df
	ld b,0e2h		;71e1   ; la pantalla, encendida
	call registro_del_video		;71e3
	xor a			;71e6
	ld (0c2cbh),a		;71e7   ; si los sprites no deben mandarse
	ld (0ec5ch),a		;71ea   ; por donde va el brillo del rotulo
vuelta_de_los_ajustes:
	ld hl,0c13ch		;71ed   ; los sprites, conforme se preparan
	ld (0c2a4h),hl		;71f0   ; donde va el sprite siguiente
	call dibuja_los_robots		;71f3   ; los dos
	ld hl,0ec5fh		;71f6   ; lo que falta para leer las palancas
	dec (hl)			;71f9   ; lo que falta para leer las palancas
	jr nz,brillo_y_cursores		;71fa
	ld (hl),004h		;71fc   ; cada cuatro vueltas
	call mueve_los_cursores		;71fe   ; los cursores
	ld a,000h		;7201
	call cambia_un_ajuste		;7203   ; lo que cambia el azul
	ld a,001h		;7206
	call cambia_un_ajuste		;7208   ; y el rojo
brillo_y_cursores:
	call pinta_los_cursores		;720b   ; las dos flechas
	ld a,(0ec5ch)		;720e   ; por donde va el brillo del rotulo
	inc a			;7211
	cp 018h		;7212   ; veinticuatro pasos
	jr nz,mira_las_teclas_2		;7214
	ld a,000h		;7216   ; a cero
mira_las_teclas_2:
	ld (0ec5ch),a		;7218   ; por donde va el brillo del rotulo
	ld c,a			;721b
	ld b,000h		;721c
	ld ix,07938h		;721e
	add ix,bc		;7222
	ld hl,0e0d8h		;7224   ; un hueco para montar los ajustes
	ld d,00ch		;7227
	ld b,010h		;7229
	ld e,001h		;722b
	call pinta_el_brillo		;722d   ; el brillo del rotulo
	ld de,02430h		;7230
	ld bc,000c0h		;7233
	call de_la_RAM_al_video		;7236
	ld a,007h		;7239
	call fila_del_teclado		;723b   ; a, cual
	and 040h		;723e   ; SELECT
	jr nz,mira_BS_y_SELECT		;7240
	ld a,002h		;7242
	call fila_del_teclado		;7244   ; a, cual
	and 080h		;7247   ; con la B
	jr nz,mira_BS_y_SELECT		;7249
	ld a,(0c59eh)		;724b   ; si el azul es una bola
	xor 0ffh		;724e   ; el azul, una bola o no
	ld (0c59eh),a		;7250   ; si el azul es una bola
	and a			;7253
	jr nz,hasta_que_suelte		;7254
	ld a,(0c5beh)		;7256   ; si el rojo es una bola
	xor 0ffh		;7259   ; y de cada dos veces, el rojo
	ld (0c5beh),a		;725b   ; si el rojo es una bola
hasta_que_suelte:
	ld a,007h		;725e
	call fila_del_teclado		;7260   ; a, cual
	and 040h		;7263
	jr z,hasta_que_suelte		;7265
mira_BS_y_SELECT:
	ld a,007h		;7267
	call fila_del_teclado		;7269   ; a, cual
	cp 09fh		;726c   ; las dos, y ninguna mas
	jr nz,mira_la_palabra		;726e
	ld hl,07389h		;7270   ; SCENE
	ld de,0186ch		;7273
	ld bc,00006h		;7276
	call de_la_RAM_al_video		;7279
elige_la_escena:
	ld a,008h		;727c
	call fila_del_teclado		;727e   ; a, cual
	ld b,001h		;7281   ; una mas
	bit 2,a		;7283   ; INS
	jr z,cambia_la_escena		;7285
	ld b,0ffh		;7287   ; una menos
	bit 3,a		;7289   ; DEL
	jr z,cambia_la_escena		;728b
	ld b,000h		;728d
cambia_la_escena:
	ld a,(0c10eh)		;728f   ; en que escena se empieza
	add a,b			;7292
	cp 040h		;7293   ; son sesenta y cuatro
	jr c,escribe_la_escena		;7295
	sub b			;7297   ; no pasa de ahi
escribe_la_escena:
	ld (0c10eh),a		;7298   ; en que escena se empieza
	inc a			;729b
	ld l,a			;729c
	ld h,000h		;729d
	ld de,01872h		;729f
	call dos_cifras		;72a2
	ld hl,04000h		;72a5   ; una espera
	call espera		;72a8   ; hl, cuanto
	ld a,007h		;72ab
	call fila_del_teclado		;72ad   ; a, cual
	cp 09fh		;72b0   ; mientras no las suelte
	jr z,elige_la_escena		;72b2
	ld hl,0186ch		;72b4
	ld bc,00008h		;72b7   ; ocho lineas: un caracter
	ld a,000h		;72ba
	call rellena_el_video_2		;72bc   ; a, con que
	xor a			;72bf
	ld (0ec5bh),a		;72c0   ; si las escenas vienen de la cinta
	jr mira_RETURN		;72c3
mira_la_palabra:
	ld a,006h		;72c5   ; seis filas del teclado
	ld hl,07395h		;72c7   ; en cada una, la tecla que toca
mira_una_fila:
	push af			;72ca
	call fila_del_teclado		;72cb   ; a, cual
	cp (hl)			;72ce   ; esa, y ninguna mas
	jr nz,mira_F1		;72cf
	inc hl			;72d1
	pop af			;72d2
	dec a			;72d3
	jr nz,mira_una_fila		;72d4
	ld hl,0738fh		;72d6   ; (TAPE)
	ld de,0186dh		;72d9
	ld bc,00006h		;72dc
	call de_la_RAM_al_video		;72df
	ld a,0ffh		;72e2   ; las escenas, de la cinta
	ld (0ec5bh),a		;72e4   ; si las escenas vienen de la cinta
	jr mira_RETURN		;72e7
mira_F1:
	pop af			;72e9
	ld a,006h		;72ea
	call fila_del_teclado		;72ec   ; a, cual
	cp 0dfh		;72ef   ; F1: del cartucho
	jr nz,mira_RETURN		;72f1
	xor a			;72f3
	ld (0ec5bh),a		;72f4   ; si las escenas vienen de la cinta
	ld hl,0186dh		;72f7
	ld bc,00006h		;72fa
	call rellena_el_video_2		;72fd   ; a, con que
mira_RETURN:
	ld hl,01000h		;7300   ; una espera
	call espera		;7303   ; hl, cuanto
	ld a,007h		;7306
	call fila_del_teclado		;7308   ; a, cual
	and 080h		;730b   ; RETURN
	jr z,deja_los_ajustes		;730d
	ld a,(0ec5dh)		;730f   ; en que linea esta el cursor del azul
	ld b,a			;7312
	ld a,(0ec5eh)		;7313   ; en que linea esta el cursor del rojo
	add a,b			;7316
	cp 00eh		;7317   ; los dos cursores, en RETURN
	jp nz,vuelta_de_los_ajustes		;7319
	call algun_boton		;731c   ; y el boton
	jp z,vuelta_de_los_ajustes		;731f
deja_los_ajustes:
	ld a,0ffh		;7322   ; FFh: si
	ld (0c2cbh),a		;7324   ; si los sprites no deben mandarse
	ret			;7327
pinta_una_barra:		; a, de quien; b, cuanto; hl, donde
	push bc			;7328
	push de			;7329
	push hl			;732a
	ex af,af'			;732b   ; lo guarda en los de repuesto
	ld a,c			;732c
	ex af,af'			;732d   ; y lo recupera
	ld c,060h		;732e   ; lleno, en azul
	and a			;7330
	jr z,lleno_o_vacio		;7331
	ld de,0000bh		;7333   ; once casillas a la derecha
	ld c,061h		;7336   ; lleno, en rojo
	add hl,de			;7338
lleno_o_vacio:
	ex af,af'			;7339   ; y lo recupera
	and a			;733a
	jr nz,pon_la_casilla		;733b
	ld c,062h		;733d   ; vacio
pon_la_casilla:
	ld e,b			;733f   ; hasta donde llega
	ld d,000h		;7340
	add hl,de			;7342
	ld a,c			;7343
	call escribe_el_video		;7344
	pop hl			;7347
	pop de			;7348
	pop bc			;7349
	ret			;734a
pinta_un_color:		; a, de quien; b, cual; hl, donde
	push bc			;734b
	push de			;734c
	push hl			;734d
	and a			;734e
	jr nz,color_del_rojo		;734f
	ex de,hl			;7351
	ld l,b			;7352
	ld h,000h		;7353
	push bc			;7355
	call dos_cifras		;7356   ; el numero
	pop bc			;7359
	inc hl			;735a
	ld a,070h		;735b   ; sus cuadros empiezan en el 70h
	add a,b			;735d   ; el cuadro de ese color
	call escribe_el_video		;735e
	jp color_pintado		;7361
color_del_rojo:
	ld de,0000ah		;7364   ; diez casillas a la derecha
	add hl,de			;7367
	ld a,070h		;7368   ; el cuadro de ese color
	add a,b			;736a
	push bc			;736b
	call escribe_el_video		;736c
	pop bc			;736f
	inc hl			;7370   ; al otro lado del nombre
	inc hl			;7371
	ex de,hl			;7372
	ld l,b			;7373
	ld h,000h		;7374
	call dos_cifras		;7376   ; el numero
color_pintado:
	pop hl			;7379
	pop de			;737a
	pop bc			;737b
	ret			;737c

; ----------------------------------------------------------------------
; DATOS cuadro_de_color: Ocho lineas
;   0x737d..0x7385  (8 bytes)
DATA_cuadro_de_color:
	defb 0ffh,081h,081h,081h,081h,081h,081h,0ffh	; 737d  ........

; ----------------------------------------------------------------------
; DATOS escenas_de_la_demostracion: La 1, la 4, la 3 y la 8
;   0x7385..0x7389  (4 bytes)
DATA_escenas_de_la_demostracion:
	defb 000h,003h,002h,007h	; 7385

; ----------------------------------------------------------------------
; DATOS texto_SCENE
;   0x7389..0x738f  (6 bytes)
DATA_texto_SCENE:
	defb 013h,003h,005h,00eh,005h,000h	; 7389

; ----------------------------------------------------------------------
; DATOS texto_TAPE
;   0x738f..0x7395  (6 bytes)
DATA_texto_TAPE:
	defb 01bh,014h,001h,010h,005h,01ch	; 738f

; ----------------------------------------------------------------------
; DATOS teclas_de_la_cinta: SHIFT, T, P, E y A, fila a fila
;   0x7395..0x739b  (6 bytes)
DATA_teclas_de_la_cinta:
	defb 0feh,0fdh,0dfh,0fbh,0bfh,0ffh	; 7395

; ======================================================================
; CODIGO 0x739b..0x73e7  (76 bytes)
; ======================================================================


pinta_los_cursores:
	di			;739b
	push bc			;739c
	push hl			;739d
	push ix		;739e
	ld ix,0c134h		;73a0   ; los sprites de los disparos
	ld a,(0ec5dh)		;73a4   ; en que linea esta el cursor del azul
	add a,a			;73a7   ; por 2
	ld c,a			;73a8
	ld b,000h		;73a9
	ld hl,073e7h		;73ab   ; el del azul
	add hl,bc			;73ae   ; el que toca
	ld a,(hl)			;73af
	inc hl			;73b0
	ld (ix+000h),a		;73b1   ; la linea del sprite 1
	ld a,(hl)			;73b4
	ld (ix+001h),a		;73b5   ; la columna del sprite 1
	ld (ix+002h),050h		;73b8   ; una flecha
	ld (ix+003h),007h		;73bc   ; el color del sprite 1
	ld bc,00004h		;73c0
	add ix,bc		;73c3
	ld a,(0ec5eh)		;73c5   ; en que linea esta el cursor del rojo
	add a,a			;73c8   ; por 2
	ld c,a			;73c9
	ld b,000h		;73ca
	ld hl,073f7h		;73cc   ; el del rojo
	add hl,bc			;73cf   ; el que toca
	ld a,(hl)			;73d0
	inc hl			;73d1
	ld (ix+000h),a		;73d2   ; la linea del sprite 1
	ld a,(hl)			;73d5
	ld (ix+001h),a		;73d6   ; la columna del sprite 1
	ld (ix+002h),06ch		;73d9   ; la otra
	ld (ix+003h),008h		;73dd   ; el color del sprite 1
	pop ix		;73e1
	pop hl			;73e3
	pop bc			;73e4
	ei			;73e5
	ret			;73e6

; ----------------------------------------------------------------------
; DATOS sitio_del_cursor: Ocho lineas a cada lado
;   0x73e7..0x7407  (32 bytes)
DATA_sitio_del_cursor:
	defb 02ah,028h,03ah,028h,04ah,028h,05ah,028h,07ah,028h,08ah,028h,09ah,028h,0aah,050h	; 73e7  *(:(J(Z(z(.(.(.P
	defb 02ah,0c8h,03ah,0c8h,04ah,0c8h,05ah,0c8h,07ah,0c8h,08ah,0c8h,09ah,0c8h,0aah,0a0h	; 73f7  *.:.J.Z.z.......

; ======================================================================
; CODIGO 0x7407..0x75f2  (491 bytes)
; ======================================================================


mueve_los_cursores:
	push bc			;7407
	push de			;7408
	push hl			;7409
	ld a,000h		;740a
	call palanca		;740c   ; las flechas
	and a			;740f
	jr nz,cursor_del_azul		;7410
	ld a,001h		;7412
	call palanca		;7414   ; o la primera palanca
cursor_del_azul:
	ld hl,0ec5dh		;7417   ; en que linea esta el cursor del azul
	ld b,(hl)			;741a   ; en que linea esta el cursor del azul
	dec b			;741b
	cp 001h		;741c   ; arriba
	jr z,apunta_el_del_azul		;741e
	inc b			;7420
	cp 005h		;7421   ; abajo
	jr nz,apunta_el_del_azul		;7423
	inc b			;7425
apunta_el_del_azul:
	ld a,b			;7426
	cp 008h		;7427   ; ocho lineas
	jr nc,cursor_del_rojo		;7429
	ld (hl),b			;742b
cursor_del_rojo:
	ld a,002h		;742c
	call palanca		;742e   ; la segunda palanca
	ld hl,0ec5eh		;7431   ; en que linea esta el cursor del rojo
	ld b,(hl)			;7434   ; en que linea esta el cursor del rojo
	dec b			;7435
	cp 001h		;7436   ; arriba
	jr z,apunta_el_del_rojo		;7438
	inc b			;743a
	cp 005h		;743b   ; abajo
	jr nz,apunta_el_del_rojo		;743d
	inc b			;743f
apunta_el_del_rojo:
	ld a,b			;7440
	cp 008h		;7441   ; ocho lineas
	jr nc,cursores_movidos		;7443
	ld (hl),b			;7445
cursores_movidos:
	pop hl			;7446
	pop de			;7447
	pop bc			;7448
	ret			;7449
cambia_un_ajuste:		; a, de quien
	push bc			;744a
	push de			;744b
	push hl			;744c
	push ix		;744d
	ld d,a			;744f
	push de			;7450
	ld a,002h		;7451
	call palanca		;7453   ; la segunda palanca
	pop de			;7456
	ld b,a			;7457
	ld ix,0c5a5h		;7458   ; el rojo: la columna
	ld hl,0c57eh		;745c   ; los ajustes del rojo: salto, paso, rayo, patada y tres colores
	ld a,(0ec5eh)		;745f   ; en que linea esta el cursor del rojo
	inc d			;7462
	dec d			;7463
	jr nz,mas_o_menos		;7464
	push de			;7466
	ld a,000h		;7467
	call palanca		;7469   ; las flechas
	and a			;746c
	jr nz,el_azul		;746d
	ld a,001h		;746f
	call palanca		;7471   ; o la primera palanca
el_azul:
	pop de			;7474
	ld b,a			;7475
	ld ix,0c585h		;7476   ; el azul: la columna
	ld hl,0c577h		;747a   ; los ajustes del azul: salto, paso, rayo, patada y tres colores
	ld a,(0ec5dh)		;747d   ; en que linea esta el cursor del azul
mas_o_menos:
	ex af,af'			;7480   ; lo guarda en los de repuesto
	ld a,b			;7481
	ld b,001h		;7482   ; uno mas
	cp 003h		;7484   ; a la derecha
	jr z,el_salto		;7486
	ld b,0ffh		;7488   ; uno menos
	cp 007h		;748a   ; a la izquierda
	jp nz,ajuste_cambiado		;748c
el_salto:
	ex af,af'			;748f   ; y lo recupera
	and a			;7490
	jr nz,el_paso		;7491
	ld a,(hl)			;7493
	add a,b			;7494
	cp 005h		;7495   ; cinco
	jp nc,ajuste_cambiado		;7497
	ld (hl),a			;749a
	ld hl,018c8h		;749b   ; su linea
	call mueve_la_barra		;749e
	jp ajuste_cambiado		;74a1
el_paso:
	inc hl			;74a4
	dec a			;74a5
	jr nz,el_rayo		;74a6
	ld a,(hl)			;74a8
	add a,b			;74a9
	cp 005h		;74aa   ; cinco
	jp nc,ajuste_cambiado		;74ac
	ld (hl),a			;74af
	ld hl,01908h		;74b0   ; su linea
	call mueve_la_barra		;74b3
	jp ajuste_cambiado		;74b6
el_rayo:
	inc hl			;74b9
	dec a			;74ba
	jr nz,la_patada		;74bb
	ld a,(hl)			;74bd
	add a,b			;74be
	cp 003h		;74bf   ; tres
	jp nc,ajuste_cambiado		;74c1
	ld (hl),a			;74c4
	ld hl,01949h		;74c5   ; su linea
	call mueve_la_barra		;74c8
	jp ajuste_cambiado		;74cb
la_patada:
	inc hl			;74ce
	dec a			;74cf
	jr nz,un_color_del_cuerpo		;74d0
	ld a,(hl)			;74d2
	add a,b			;74d3
	cp 003h		;74d4   ; tres
	jp nc,ajuste_cambiado		;74d6
	ld (hl),a			;74d9
	ld hl,01989h		;74da   ; su linea
	call mueve_la_barra		;74dd
	jp ajuste_cambiado		;74e0
un_color_del_cuerpo:
	inc hl			;74e3
	dec a			;74e4
	jr nz,el_otro_color		;74e5
	ld a,(hl)			;74e7
	add a,b			;74e8
	and 00fh		;74e9   ; dieciseis
	ld (hl),a			;74eb
	ld b,a			;74ec
	ld a,(ix+008h)		;74ed   ; sus dos colores
	and 0f0h		;74f0
	or b			;74f2   ; en la mitad de abajo
	ld (ix+008h),a		;74f3   ; sus dos colores
	ld hl,01a09h		;74f6   ; su linea
	ld a,d			;74f9
	call pinta_un_color		;74fa   ; a, de quien; b, cual; hl, donde
	jr ajuste_cambiado		;74fd
el_otro_color:
	inc hl			;74ff
	dec a			;7500
	jr nz,el_color_del_fusil		;7501
	ld a,(hl)			;7503
	add a,b			;7504
	and 00fh		;7505   ; dieciseis
	ld (hl),a			;7507
	ld b,a			;7508
	ld a,(ix+008h)		;7509   ; sus dos colores
	and 00fh		;750c
	ld e,a			;750e
	ld a,b			;750f
	rlca			;7510   ; los bits altos, abajo
	rlca			;7511
	rlca			;7512
	rlca			;7513
	or e			;7514   ; en la mitad de arriba
	ld (ix+008h),a		;7515   ; sus dos colores
	ld hl,01a49h		;7518   ; su linea
	ld a,d			;751b
	call pinta_un_color		;751c   ; a, de quien; b, cual; hl, donde
	jr ajuste_cambiado		;751f
el_color_del_fusil:
	inc hl			;7521
	dec a			;7522
	jr nz,ajuste_cambiado		;7523
	ld a,(hl)			;7525
	add a,b			;7526
	and 00fh		;7527   ; dieciseis
	ld (hl),a			;7529
	ld (ix+009h),a		;752a   ; el color de su fusil
	ld b,a			;752d
	ld hl,01a89h		;752e   ; su linea
	ld a,d			;7531
	call pinta_un_color		;7532   ; a, de quien; b, cual; hl, donde
ajuste_cambiado:
	pop ix		;7535
	pop hl			;7537
	pop de			;7538
	pop bc			;7539
	ret			;753a
mueve_la_barra:
	push af			;753b
	sub b			;753c
	ld b,a			;753d
	ld a,d			;753e
	ld c,000h		;753f
	call pinta_una_barra		;7541   ; borra la de antes
	pop af			;7544
	ld b,a			;7545
	ld a,d			;7546
	ld c,001h		;7547
	call pinta_una_barra		;7549   ; y pinta la nueva
	ret			;754c

; ----------------------------------------------------------------------
; ===== ENTRAR Y SALIR DE LA ESCENA =====
; ----------------------------------------------------------------------
saca_la_escena:
	push bc			;754d
	push de			;754e
	push hl			;754f
	ld hl,068dch		;7550   ; el sonido
	call efecto		;7553   ; hl, cual
	ld hl,0c13ch		;7556   ; los sprites, conforme se preparan
	ld (0c2a4h),hl		;7559   ; donde va el sprite siguiente
	xor a			;755c
	ld (0c2a8h),a		;755d   ; cuantos destellos van en este cuadro
	ld hl,01f80h		;7560
	ld bc,00080h		;7563   ; los sprites, fuera
	ld a,0c0h		;7566
	call rellena_el_video_2		;7568   ; a, con que
	ld hl,01880h		;756b   ; por la izquierda las filas pares
	ld de,018bfh		;756e   ; y por la derecha las impares
	ld c,020h		;7571   ; treinta y dos pasos
borra_una_columna:
	push de			;7573
	push hl			;7574
	ld b,00ah		;7575   ; diez parejas de filas
borra_una_pareja:
	push bc			;7577
	ld a,000h		;7578
	call escribe_el_video		;757a
	ex de,hl			;757d
	ld a,000h		;757e
	call escribe_el_video		;7580
	ld bc,00040h		;7583   ; dos filas mas abajo
	add hl,bc			;7586
	ex de,hl			;7587
	add hl,bc			;7588
	pop bc			;7589
	djnz borra_una_pareja		;758a
	ld hl,00400h		;758c   ; una espera
	call espera		;758f   ; hl, cuanto
	pop hl			;7592
	pop de			;7593
	inc hl			;7594
	dec de			;7595
	dec c			;7596
	jr nz,borra_una_columna		;7597
	pop hl			;7599
	pop de			;759a
	pop bc			;759b
	ret			;759c
mete_la_escena:
	push bc			;759d
	push de			;759e
	push hl			;759f
	ld hl,068dch		;75a0   ; el sonido
	call efecto		;75a3   ; hl, cual
	ld hl,01880h		;75a6   ; por la izquierda las filas pares
	ld de,018bfh		;75a9   ; y por la derecha las impares
	ld ix,0e958h		;75ac   ; el campo, casilla a casilla
	ld iy,0e997h		;75b0   ; el campo, casilla a casilla
	ld c,020h		;75b4   ; treinta y dos pasos
pon_una_columna:
	push de			;75b6
	push hl			;75b7
	push ix		;75b8
	push iy		;75ba
	ld b,00ah		;75bc   ; diez parejas de filas
pon_una_pareja:
	push bc			;75be
	ld a,(ix+000h)		;75bf   ; una casilla de la izquierda
	call escribe_el_video		;75c2
	ex de,hl			;75c5
	ld a,(iy+000h)		;75c6   ; una casilla de la derecha
	call escribe_el_video		;75c9
	ld bc,00040h		;75cc   ; dos filas mas abajo
	add hl,bc			;75cf
	ex de,hl			;75d0
	add hl,bc			;75d1
	add ix,bc		;75d2
	add iy,bc		;75d4   ; la siguiente
	pop bc			;75d6
	djnz pon_una_pareja		;75d7
	ld hl,00400h		;75d9   ; una espera
	call espera		;75dc   ; hl, cuanto
	pop iy		;75df
	pop ix		;75e1
	pop hl			;75e3
	pop de			;75e4
	inc hl			;75e5
	inc ix		;75e6
	dec de			;75e8
	dec iy		;75e9
	dec c			;75eb
	jr nz,pon_una_columna		;75ec
	pop hl			;75ee
	pop de			;75ef
	pop bc			;75f0
	ret			;75f1

; ----------------------------------------------------------------------
; DATOS montaje_del_marcador: Ordenes: de donde, a donde y cuanto
;   0x75f2..0x767e  (140 bytes)
DATA_montaje_del_marcador:
	defb 001h,000h,000h,000h,018h,000h,002h,060h,079h,000h,000h,080h,001h,002h,0e0h,07ah	; 75f2  .......`y......z
	defb 008h,002h,010h,000h,002h,0f0h,07ah,080h,001h,038h,000h,002h,0f0h,07ah,0c0h,001h	; 7602  ......z..8...z..
	defb 038h,000h,002h,0d8h,0c8h,000h,003h,000h,005h,002h,0d8h,0c5h,000h,008h,000h,008h	; 7612  8...............
	defb 002h,0d8h,0c5h,000h,010h,000h,008h,001h,000h,020h,008h,000h,000h,001h,008h,020h	; 7622  ......... ..... 
	defb 0f8h,017h,0e1h,002h,028h,07bh,008h,022h,010h,000h,002h,038h,07bh,080h,021h,040h	; 7632  ....({."...8{.!@
	defb 000h,002h,078h,07bh,0c0h,021h,040h,000h,001h,040h,022h,0c0h,000h,0c1h,002h,0d8h	; 7642  ..x{.!@..@".....
	defb 0d0h,000h,023h,000h,005h,002h,0d8h,0cdh,000h,028h,000h,008h,002h,0d8h,0cdh,000h	; 7652  ..#......(......
	defb 030h,000h,008h,005h,0d8h,0e8h,004h,020h,040h,006h,0e2h,0e8h,002h,00ch,048h,005h	; 7662  0...... @.....H.
	defb 058h,0e9h,014h,020h,000h,001h,080h,01fh,080h,000h,0c0h,000h	; 7672  X.. ........

; ----------------------------------------------------------------------
; DATOS letreros_del_marcador
;   0x767e..0x76dd  (95 bytes)
DATA_letreros_del_marcador:
	defb 0d8h,0e8h,033h,030h,030h,030h,030h,030h,030h,034h,0feh,010h,03bh,038h,038h,038h	; 767e  ..30000004..;888
	defb 038h,038h,038h,03ch,031h,020h,020h,020h,020h,020h,020h,032h,0feh,010h,039h,020h	; 768e  888<1      2..9 
	defb 020h,020h,020h,020h,020h,03ah,031h,005h,01bh,020h,020h,020h,01ch,032h,0feh,005h	; 769e       :1..   .2..
	defb 041h,041h,041h,042h,042h,042h,0feh,005h,039h,005h,01bh,020h,020h,020h,01ch,03ah	; 76ae  AAABBB..9..   .:
	defb 035h,037h,037h,037h,037h,037h,037h,036h,0feh,004h,013h,003h,005h,00eh,005h,040h	; 76be  57777776.......@
	defb 020h,021h,0feh,004h,03dh,03fh,03fh,03fh,03fh,03fh,03fh,03eh,0ffh,0ffh,0ffh	; 76ce   !..=??????>...

; ----------------------------------------------------------------------
; DATOS montaje_de_la_portada: Las mismas ordenes
;   0x76dd..0x7799  (188 bytes)
DATA_montaje_de_la_portada:
	defb 001h,000h,000h,000h,018h,000h,002h,060h,079h,000h,000h,080h,001h,002h,060h,079h	; 76dd  .......`y.....`y
	defb 080h,001h,080h,001h,002h,0e0h,07ah,000h,003h,010h,000h,002h,0e0h,07ah,010h,003h	; 76ed  ......z......z..
	defb 010h,000h,002h,058h,0d8h,000h,004h,0f0h,003h,002h,060h,079h,000h,008h,080h,001h	; 76fd  ...X......`y....
	defb 002h,060h,079h,080h,009h,080h,001h,002h,0e0h,07ah,000h,00bh,010h,000h,002h,0e0h	; 770d  .`y......z......
	defb 07ah,010h,00bh,010h,000h,002h,0c8h,07ch,020h,00bh,050h,000h,002h,060h,079h,000h	; 771d  z......| .P..`y.
	defb 010h,080h,001h,002h,060h,079h,080h,011h,080h,001h,002h,0e0h,07ah,000h,013h,010h	; 772d  ....`y......z...
	defb 000h,002h,0e0h,07ah,010h,013h,010h,000h,002h,048h,07ch,000h,014h,080h,000h,001h	; 773d  ...z.....H|.....
	defb 000h,020h,000h,018h,0e1h,001h,080h,021h,080h,001h,0f5h,002h,028h,07bh,000h,023h	; 774d  . .....!....({.#
	defb 010h,000h,001h,000h,024h,000h,004h,0c1h,001h,080h,029h,080h,001h,0f5h,002h,028h	; 775d  ....$.....)....(
	defb 07bh,000h,02bh,010h,000h,001h,080h,031h,080h,001h,0f5h,002h,028h,07bh,000h,033h	; 776d  {.+....1....({.3
	defb 010h,000h,005h,0d8h,0e8h,018h,020h,000h,006h,045h,0e9h,001h,006h,080h,002h,0d8h	; 777d  ...... ..E......
	defb 0e8h,000h,018h,000h,003h,001h,080h,01fh,080h,000h,0c0h,000h	; 778d  ............

; ----------------------------------------------------------------------
; DATOS montaje_de_las_marcas: El logotipo de ASCII y el nombre de Yellow Horn
;   0x7799..0x77b5  (28 bytes)
DATA_montaje_de_las_marcas:
	defb 006h,042h,0e9h,002h,00ch,086h,002h,0d8h,0e8h,000h,018h,000h,003h,000h,006h,03ch	; 7799  .B.............<
	defb 0e9h,004h,018h,09eh,002h,0d8h,0e8h,000h,018h,000h,003h,000h	; 77a9  ............

; ----------------------------------------------------------------------
; DATOS textos_de_la_portada: HIGH SCORE, (C) 1984/1985 Y.TAKATA...
;   0x77b5..0x782a  (117 bytes)
DATA_textos_de_la_portada:
	defb 0ffh,0e8h,008h,009h,007h,008h,01fh,013h,003h,00fh,012h,005h,0feh,007h,020h,0ffh	; 77b5  .............. .
	defb 0ddh,0e9h,01bh,003h,01ch,000h,021h,029h,028h,024h,02eh,021h,029h,028h,025h,000h	; 77c5  ......!)($.!)(%.
	defb 019h,01dh,014h,001h,00bh,001h,014h,001h,0ffh,020h,0eah,064h,065h,066h,067h,068h	; 77d5  ......... .defgh
	defb 0feh,01bh,069h,06ah,06bh,06ch,06dh,003h,00fh,012h,010h,00fh,012h,001h,014h,009h	; 77e5  ..ijklm.........
	defb 00fh,00eh,0ffh,041h,0ebh,030h,040h,045h,043h,038h,030h,044h,042h,039h,037h,037h	; 77f5  ...A.0@EC80DB977
	defb 035h,042h,030h,0ffh,0bah,0ebh,010h,012h,00fh,007h,012h,001h,00dh,005h,004h,000h	; 7805  5B0.............
	defb 002h,019h,080h,081h,082h,083h,084h,085h,086h,087h,088h,089h,08ah,08bh,08ch,08dh	; 7815  ................
	defb 08eh,08fh,0ffh,0ffh,0ffh	; 7825

; ----------------------------------------------------------------------
; DATOS texto_1_MAN
;   0x782a..0x783d  (19 bytes)
DATA_texto_1_MAN:
	defb 001h,0ebh,030h,051h,030h,03dh,031h,03eh,030h,000h,022h,000h,00dh,005h,00eh,000h	; 782a  ..0Q0=1>0.".....
	defb 0ffh,0ffh,0ffh	; 783a

; ----------------------------------------------------------------------
; DATOS texto_2_MEN
;   0x783d..0x7850  (19 bytes)
DATA_texto_2_MEN:
	defb 001h,0ebh,000h,021h,000h,00dh,001h,00eh,000h,030h,052h,030h,03dh,035h,03eh,030h	; 783d  ...!.....0R0=5>0
	defb 0ffh,0ffh,0ffh	; 784d

; ----------------------------------------------------------------------
; DATOS texto_DEMO
;   0x7850..0x785d  (13 bytes)
DATA_texto_DEMO:
	defb 044h,0e9h,040h,040h,004h,005h,00dh,00fh,040h,040h,0ffh,0ffh,0ffh	; 7850  D.@@....@@...

; ----------------------------------------------------------------------
; DATOS montaje_de_los_ajustes
;   0x785d..0x7870  (19 bytes)
DATA_montaje_de_los_ajustes:
	defb 001h,080h,01fh,080h,000h,0c0h,005h,0d8h,0e8h,018h,020h,000h,006h,0e2h,0e8h,002h	; 785d  .......... .....
	defb 00ch,086h,000h	; 786d

; ----------------------------------------------------------------------
; DATOS textos_de_los_ajustes: SET PARAMETERS y SET BODY COLOR
;   0x7870..0x7908  (152 bytes)
DATA_textos_de_los_ajustes:
	defb 05fh,0e9h,030h,030h,043h,035h,044h,030h,040h,031h,042h,031h,03dh,035h,044h,035h	; 7870  _.00C5D0@1B1=5D5
	defb 042h,043h,030h,030h,0ffh,084h,0e9h,02ah,02bh,0feh,009h,02ah,02bh,0ffh,0a0h,0e9h	; 7880  BC00...*+..*+...
	defb 062h,062h,062h,062h,062h,000h,00ah,015h,00dh,010h,000h,062h,062h,062h,062h,062h	; 7890  bbbbb......bbbbb
	defb 0feh,030h,062h,062h,062h,062h,062h,000h,017h,001h,00ch,00bh,000h,062h,062h,062h	; 78a0  .0bbbbb......bbb
	defb 062h,062h,0feh,030h,000h,062h,062h,062h,000h,000h,002h,005h,001h,00dh,000h,000h	; 78b0  bb.0.bbb........
	defb 062h,062h,062h,000h,0feh,030h,000h,062h,062h,062h,000h,000h,00bh,009h,003h,00bh	; 78c0  bbb..0.bbb......
	defb 000h,000h,062h,062h,062h,000h,0ffh,09fh,0eah,030h,030h,043h,035h,044h,030h,032h	; 78d0  ..bbb....00C5D02
	defb 03fh,034h,049h,030h,033h,03fh,03ch,03fh,042h,030h,030h,0feh,035h,002h,001h,013h	; 78e0  ?4I03?<?B00.5...
	defb 005h,0feh,03ch,010h,001h,012h,014h,0feh,03ch,007h,015h,00eh,000h,0feh,03bh,042h	; 78f0  ..<.....<.....;B
	defb 035h,044h,045h,042h,03eh,0ffh,0ffh,0ffh	; 7900  5DEB>...

; ----------------------------------------------------------------------
; DATOS rotulo: Las letras de WARROID, un bit por cuadro
;   0x7908..0x7938  (48 bytes)
DATA_rotulo:
	defb 000h,06dh,06dh,06dh,06dh,06dh,06dh,07fh,000h,09eh,096h,096h,0bfh,0b7h,0b7h,0b7h	; 7908  .mmmmmm.........
	defb 000h,07eh,066h,066h,07ch,06ch,06eh,06eh,000h,0fdh,0cdh,0cdh,0f9h,0d9h,0ddh,0ddh	; 7918  .~ff|lnn........
	defb 000h,0f9h,099h,099h,0bbh,0bbh,0bbh,0fbh,000h,0beh,0b6h,0b6h,0b7h,0b7h,0b7h,0bfh	; 7928  ................

; ----------------------------------------------------------------------
; DATOS brillo_del_rotulo: Los colores que lo recorren
;   0x7938..0x7960  (40 bytes)
DATA_brillo_del_rotulo:
	defb 0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,021h,021h	; 7938  ..............!!
	defb 031h,031h,0f1h,0f1h,031h,031h,021h,021h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h	; 7948  11..11!!........
	defb 0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h	; 7958  ........

; ----------------------------------------------------------------------
; DATOS letras
;   0x7960..0x7ae0  (384 bytes)
DATA_letras:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,07ch,04ch,04ch,0feh,0ceh,0ceh,0ceh,000h	; 7960  ........|LL.....
	defb 0fch,0cch,0cch,0feh,0ceh,0ceh,0feh,000h,0feh,0c0h,0c0h,0e0h,0e0h,0e0h,0feh,000h	; 7970  ................
	defb 0fch,0cch,0cch,0ceh,0ceh,0ceh,0feh,000h,0feh,0c0h,0c0h,0fch,0e0h,0e0h,0feh,000h	; 7980  ................
	defb 0feh,0c0h,0c0h,0fch,0e0h,0e0h,0e0h,000h,0feh,0c0h,0c0h,0eeh,0e6h,0e6h,0feh,000h	; 7990  ................
	defb 046h,046h,046h,0feh,0ceh,0ceh,0ceh,000h,00ch,00ch,00ch,01ch,01ch,01ch,01ch,000h	; 79a0  FFF.............
	defb 018h,018h,018h,01ch,01ch,01ch,07ch,000h,0cch,0cch,0cch,0f8h,0ceh,0ceh,0ceh,000h	; 79b0  ......|.........
	defb 0c0h,0c0h,0c0h,0e0h,0e0h,0e0h,0feh,000h,0feh,0b6h,0b6h,0b6h,0b6h,0b6h,0b6h,000h	; 79c0  ................
	defb 0feh,0c6h,0c6h,0ceh,0ceh,0ceh,0ceh,000h,0feh,0c6h,0c6h,0ceh,0ceh,0ceh,0feh,000h	; 79d0  ................
	defb 0feh,0c6h,0c6h,0feh,0e0h,0e0h,0e0h,000h,0feh,0c6h,0c6h,0deh,0deh,0ceh,0feh,000h	; 79e0  ................
	defb 0feh,0c6h,0c6h,0fch,0cch,0ceh,0ceh,000h,0feh,0c0h,0c0h,0feh,00eh,00eh,0feh,000h	; 79f0  ................
	defb 0feh,018h,018h,038h,038h,038h,038h,000h,0c6h,0c6h,0c6h,0ceh,0ceh,0ceh,0feh,000h	; 7a00  ...8888.........
	defb 0c6h,0c6h,0c6h,0ceh,04ch,07ch,07ch,000h,0b6h,0b6h,0b6h,0b6h,0b6h,0b6h,0feh,000h	; 7a10  ....L||.........
	defb 0c6h,0c6h,0c6h,07ch,0ceh,0ceh,0ceh,000h,0c6h,0c6h,0c6h,0feh,01ch,01ch,01ch,000h	; 7a20  ...|............
	defb 0feh,006h,006h,07ch,0e0h,0e0h,0feh,000h,018h,030h,030h,030h,030h,030h,018h,000h	; 7a30  ...|.....00000..
	defb 030h,018h,018h,018h,018h,018h,030h,000h,000h,000h,000h,000h,000h,018h,018h,000h	; 7a40  0.....0.........
	defb 010h,028h,042h,000h,000h,000h,000h,000h,000h,000h,000h,07ch,000h,000h,000h,000h	; 7a50  .(B........|....
	defb 07eh,046h,046h,0ceh,0ceh,0ceh,0feh,000h,018h,018h,018h,038h,038h,038h,038h,000h	; 7a60  ~FF........8888.
	defb 0fch,006h,006h,0feh,0c0h,0c0h,0feh,000h,0fch,00ch,00ch,07eh,00eh,00eh,0feh,000h	; 7a70  ...........~....
	defb 006h,046h,046h,0ceh,0ceh,0feh,00eh,000h,0feh,0c0h,0c0h,0feh,00eh,00eh,0feh,000h	; 7a80  .FF.............
	defb 07ch,0c0h,0c0h,0feh,0ceh,0ceh,0feh,000h,0feh,006h,00eh,00eh,00eh,00eh,00eh,000h	; 7a90  |...............
	defb 07ch,04ch,04ch,0feh,0ceh,0ceh,0feh,000h,0feh,0c6h,0c6h,0feh,00eh,00eh,00eh,000h	; 7aa0  |LL.............
	defb 000h,000h,000h,089h,0dah,0abh,08ah,08ah,000h,000h,000h,092h,052h,0cch,052h,052h	; 7ab0  ............R.RR
	defb 010h,018h,0fch,0feh,0fch,018h,010h,000h,008h,018h,03eh,07eh,03eh,018h,008h,000h	; 7ac0  ..........>~>...
	defb 002h,004h,008h,010h,020h,040h,080h,000h,0feh,0ceh,00eh,03eh,010h,000h,038h,000h	; 7ad0  .... @.....>..8.

; ----------------------------------------------------------------------
; DATOS caracteres_del_marco
;   0x7ae0..0x7c48  (360 bytes)
DATA_caracteres_del_marco:
	defb 000h,000h,0ffh,081h,081h,081h,0ffh,000h,000h,000h,0ffh,081h,081h,081h,0ffh,000h	; 7ae0  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh	; 7af0  ................
	defb 07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,000h,080h,0c0h,0e0h,0f0h,0f8h,0fch,0feh	; 7b00  ................
	defb 000h,001h,003h,007h,00fh,01fh,03fh,07fh,0feh,0fch,0f8h,0f0h,0e0h,0c0h,080h,000h	; 7b10  ......?.........
	defb 07fh,03fh,01fh,00fh,007h,003h,001h,000h,011h,011h,0ffh,0f5h,0f5h,0f5h,0ffh,011h	; 7b20  .?..............
	defb 011h,011h,0ffh,0f8h,0f8h,0f8h,0ffh,011h,071h,071h,071h,071h,071h,071h,071h,011h	; 7b30  ........qqqqqqq.
	defb 051h,051h,051h,051h,051h,051h,051h,051h,051h,051h,051h,051h,051h,051h,051h,051h	; 7b40  QQQQQQQQQQQQQQQQ
	defb 057h,057h,057h,057h,057h,057h,057h,051h,057h,057h,057h,057h,057h,057h,057h,051h	; 7b50  WWWWWWWQWWWWWWWQ
	defb 054h,054h,054h,054h,054h,054h,054h,054h,054h,054h,054h,054h,054h,054h,054h,054h	; 7b60  TTTTTTTTTTTTTTTT
	defb 054h,054h,054h,054h,054h,054h,054h,054h,091h,091h,091h,091h,091h,091h,091h,011h	; 7b70  TTTTTTTT........
	defb 081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h,081h	; 7b80  ................
	defb 089h,089h,089h,089h,089h,089h,089h,081h,089h,089h,089h,089h,089h,089h,089h,081h	; 7b90  ................
	defb 086h,086h,086h,086h,086h,086h,086h,086h,086h,086h,086h,086h,086h,086h,086h,086h	; 7ba0  ................
	defb 086h,086h,086h,086h,086h,086h,086h,086h,000h,000h,000h,000h,000h,000h,000h,0ffh	; 7bb0  ................
	defb 018h,03ch,07eh,018h,018h,07eh,03ch,018h,03ch,018h,0bdh,0a5h,0a5h,0bdh,018h,03ch	; 7bc0  .<~..~<.<......<
	defb 0ffh,07eh,03ch,018h,018h,03ch,07eh,0ffh,0ffh,07eh,03ch,018h,018h,03ch,07eh,0ffh	; 7bd0  .~<..<~..~<..<~.
	defb 07eh,07eh,03ch,018h,018h,03ch,07eh,07eh,07eh,07eh,03ch,0fbh,0d1h,080h,000h,000h	; 7be0  ~~<..<~~~~<.....
	defb 03eh,01fh,00fh,01fh,00fh,00fh,01fh,01fh,07ch,0fch,0f8h,0f0h,0f0h,0f8h,0fch,078h	; 7bf0  >.......|......x
	defb 000h,000h,000h,000h,000h,000h,000h,040h,0f0h,0f0h,0f0h,0fbh,0abh,0a0h,0a0h,0a0h	; 7c00  .......@........
	defb 0d0h,080h,0d0h,0d8h,0d8h,0d0h,080h,0d0h,070h,075h,075h,075h,045h,045h,045h,040h	; 7c10  ........puuuEEE@
	defb 0e0h,0e7h,0e7h,0e7h,057h,057h,057h,050h,0e0h,0e7h,0e7h,0e7h,057h,057h,057h,050h	; 7c20  ....WWWP....WWWP
	defb 0e0h,0e7h,0e7h,070h,070h,070h,070h,070h,0e0h,0e0h,0e0h,070h,070h,050h,050h,050h	; 7c30  ...ppppp...ppPPP
	defb 0e0h,0e0h,0e0h,070h,070h,050h,050h,050h	; 7c40  ...ppPPP

; ----------------------------------------------------------------------
; DATOS marcas: ASCII y Yellow Horn
;   0x7c48..0x7d18  (208 bytes)
DATA_marcas:
	defb 006h,006h,007h,003h,001h,001h,001h,000h,06fh,06ch,0ech,0cfh,08ch,08ch,08fh,000h	; 7c48  ........ol......
	defb 0d8h,018h,018h,098h,018h,018h,0dfh,000h,030h,030h,030h,030h,030h,0b1h,0bfh,000h	; 7c58  ........00000...
	defb 03ch,066h,066h,066h,066h,066h,03ch,000h,0c3h,0c3h,0c3h,0dbh,0dbh,0ffh,066h,000h	; 7c68  <fffff<.......f.
	defb 019h,019h,019h,01fh,019h,019h,019h,000h,09eh,0b3h,0b3h,0b3h,0b3h,0b3h,09eh,000h	; 7c78  ................
	defb 07ch,066h,066h,07ch,066h,066h,066h,000h,0cch,0cch,0ech,0fch,0dch,0cch,0cch,000h	; 7c88  |ff|fff.........
	defb 03ch,066h,060h,060h,060h,066h,03ch,000h,078h,0cch,0cch,0cch,0cch,0cdh,079h,000h	; 7c98  <f```f<.x.....y.
	defb 003h,003h,003h,003h,003h,0b3h,0b3h,010h,00fh,003h,003h,003h,003h,013h,0f3h,000h	; 7ca8  ................
	defb 0dfh,019h,019h,019h,019h,019h,01fh,000h,000h,080h,080h,080h,080h,0b0h,030h,000h	; 7cb8  ..............0.
	defb 000h,000h,000h,001h,001h,003h,003h,006h,000h,000h,0e7h,0efh,0eeh,0eeh,0efh,0e7h	; 7cc8  ................
	defb 000h,000h,0e3h,0f7h,077h,077h,007h,087h,000h,000h,0f3h,0fbh,03bh,03bh,003h,003h	; 7cd8  ....ww......;;..
	defb 000h,000h,0b8h,0b8h,0b8h,0b8h,0b8h,0b8h,006h,00ch,00ch,01fh,01fh,030h,030h,000h	; 7ce8  .............00.
	defb 0e3h,0e1h,0e0h,0eeh,0eeh,0efh,0e7h,000h,0c7h,0e7h,0f7h,077h,077h,0f7h,0e3h,000h	; 7cf8  ...........ww...
	defb 003h,003h,003h,03bh,03bh,0fbh,0f3h,000h,0b8h,0b8h,0b8h,0b8h,0b8h,0b8h,0b8h,000h	; 7d08  ...;;...........

; ----------------------------------------------------------------------
; DATOS puntas_de_los_fusiles
;   0x7d18..0x7ded  (213 bytes)
DATA_puntas_de_los_fusiles:
	defb 000h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,000h,000h,018h,018h,030h,070h,0e0h,0c0h	; 7d18  ............0p..
	defb 000h,000h,008h,01ch,038h,070h,0e0h,0c0h,000h,000h,000h,000h,006h,01eh,0f8h,030h	; 7d28  ....8p.........0
	defb 0feh,0feh,000h,000h,000h,000h,000h,000h,0c0h,0e0h,070h,03ch,00ch,000h,000h,000h	; 7d38  ..........p<....
	defb 0c0h,0e0h,070h,038h,01ch,008h,000h,000h,0c0h,0c0h,0c0h,060h,060h,030h,030h,000h	; 7d48  ..p8.......``00.
	defb 003h,003h,003h,006h,006h,00ch,00ch,000h,003h,007h,00ch,01ch,038h,010h,000h,000h	; 7d58  ............8...
	defb 003h,007h,00eh,03ch,030h,000h,000h,000h,07fh,07fh,000h,000h,000h,000h,000h,000h	; 7d68  ...<0...........
	defb 000h,000h,000h,000h,060h,078h,01fh,007h,000h,000h,010h,038h,01ch,00eh,007h,003h	; 7d78  ....`x.....8....
	defb 000h,000h,018h,018h,00ch,00eh,007h,003h,000h,003h,003h,003h,003h,003h,003h,003h	; 7d88  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 7d98  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 7da8  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 7db8  ................
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; 7dc8  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 7dd8  ................
	defb 000h,0ffh,000h,0ffh,000h	; 7de8

; ----------------------------------------------------------------------
; DATOS robots_comprimidos: Sus sprites
;   0x7ded..0x8484  (1687 bytes)
DATA_robots_comprimidos:
	defb 080h,008h,097h,006h,083h,000h,000h,07fh,083h,0ffh,003h,07fh,03fh,007h,007h,086h	; 7ded  ............?...
	defb 000h,000h,0deh,085h,0ffh,001h,0deh,0c0h,086h,000h,007h,01ch,099h,099h,098h,0f8h	; 7dfd  ................
	defb 078h,038h,007h,088h,000h,006h,0a1h,0a9h,029h,029h,02fh,021h,0c0h,087h,000h,000h	; 7e0d  x8......))/!....
	defb 07bh,085h,0ffh,001h,07bh,003h,086h,000h,000h,0feh,083h,0ffh,003h,0feh,0fch,0e0h	; 7e1d  {...{...........
	defb 0e0h,087h,000h,006h,085h,095h,094h,094h,0f4h,084h,003h,087h,000h,007h,038h,099h	; 7e2d  ..............8.
	defb 099h,019h,01fh,01eh,01ch,0e0h,084h,000h,001h,003h,007h,082h,00fh,005h,01fh,01fh	; 7e3d  ................
	defb 00fh,00fh,007h,003h,082h,001h,002h,000h,000h,0c0h,082h,0e0h,003h,0f0h,0f0h,0f8h	; 7e4d  ................
	defb 0f8h,082h,0fch,083h,0feh,00bh,000h,003h,006h,00eh,00fh,007h,008h,008h,004h,004h	; 7e5d  ................
	defb 002h,001h,084h,000h,010h,0c0h,000h,000h,0e0h,000h,000h,0c0h,0c0h,004h,03ch,000h	; 7e6d  ..............<.
	defb 078h,040h,042h,0feh,000h,003h,082h,007h,003h,00fh,00fh,01fh,01fh,082h,03fh,083h	; 7e7d  x@B...........?.
	defb 07fh,002h,000h,0c0h,0e0h,082h,0f0h,005h,0f8h,0f8h,0f0h,0f0h,0e0h,0c0h,082h,080h	; 7e8d  ................
	defb 01ch,000h,000h,003h,000h,000h,007h,000h,000h,003h,003h,020h,03ch,000h,01eh,002h	; 7e9d  ........... <...
	defb 042h,07fh,000h,0c0h,060h,070h,0f0h,0e0h,010h,010h,020h,020h,040h,080h,084h,000h	; 7ead  B...`p....  @...
	defb 000h,001h,082h,003h,084h,00fh,000h,003h,083h,007h,001h,003h,0f0h,088h,0f8h,000h	; 7ebd  ................
	defb 0f0h,083h,0f8h,002h,0f0h,000h,001h,082h,003h,084h,004h,001h,003h,000h,082h,001h	; 7ecd  ................
	defb 011h,003h,0f0h,080h,080h,0f8h,0f8h,008h,0c0h,0c0h,000h,000h,0f0h,000h,0e0h,000h	; 7edd  ................
	defb 000h,0f0h,00fh,088h,01fh,000h,00fh,083h,01fh,002h,00fh,000h,080h,082h,0c0h,084h	; 7eed  ................
	defb 0f0h,000h,0c0h,083h,0e0h,012h,0c0h,00fh,001h,001h,01fh,01fh,010h,003h,003h,000h	; 7efd  ................
	defb 000h,00fh,000h,007h,000h,000h,00fh,000h,080h,082h,0c0h,084h,020h,001h,0c0h,000h	; 7f0d  ............ ...
	defb 082h,080h,000h,0c0h,082h,000h,00eh,001h,001h,007h,00fh,00fh,01fh,01fh,00fh,01fh	; 7f1d  ................
	defb 01fh,03fh,03fh,01fh,000h,078h,084h,0fch,002h,0f8h,0f8h,0f0h,083h,0e0h,001h,0c0h	; 7f2d  .??..x..........
	defb 0c0h,082h,000h,017h,001h,001h,002h,004h,004h,008h,00fh,000h,000h,007h,008h,008h	; 7f3d  ................
	defb 01fh,000h,078h,0c0h,0c0h,0fch,00ch,0c0h,0c0h,000h,000h,0e0h,083h,000h,002h,0c0h	; 7f4d  ..x.............
	defb 000h,01eh,084h,03fh,002h,01fh,01fh,00fh,082h,007h,082h,003h,082h,000h,017h,080h	; 7f5d  ...?............
	defb 080h,0e0h,0f0h,0f0h,0f8h,0f8h,0f0h,0f8h,0f8h,0fch,0fch,0f8h,000h,01eh,003h,003h	; 7f6d  ................
	defb 03fh,030h,003h,003h,000h,000h,007h,083h,000h,000h,003h,082h,000h,00ch,080h,080h	; 7f7d  ?0..............
	defb 040h,020h,020h,010h,0f0h,000h,000h,0e0h,010h,010h,0f8h,083h,000h,003h,003h,007h	; 7f8d  @  .............
	defb 00fh,01fh,082h,00fh,083h,01fh,000h,00fh,082h,000h,004h,03ch,07eh,0ffh,0ffh,0feh	; 7f9d  ...........<~...
	defb 082h,0f8h,004h,0f0h,0c0h,0f8h,0fch,0feh,084h,000h,00ah,001h,002h,004h,008h,008h	; 7fad  ................
	defb 00eh,001h,007h,004h,004h,00fh,082h,000h,00ch,03ch,072h,071h,038h,01ch,0c8h,0c0h	; 7fbd  .........<rq8...
	defb 000h,000h,080h,010h,018h,01ch,082h,000h,004h,03ch,07eh,0ffh,0ffh,07fh,082h,01fh	; 7fcd  .........<~.....
	defb 004h,00fh,003h,01fh,03fh,07fh,083h,000h,003h,0c0h,0e0h,0f0h,0f8h,082h,0f0h,083h	; 7fdd  ....?...........
	defb 0f8h,000h,0f0h,082h,000h,00ch,03ch,04eh,08eh,01ch,038h,013h,003h,000h,000h,001h	; 7fed  ......<N..8.....
	defb 008h,018h,038h,084h,000h,015h,080h,040h,020h,010h,010h,070h,080h,0e0h,020h,020h	; 7ffd  ..8....@ ..p..  
	defb 0f0h,000h,000h,001h,003h,003h,007h,00fh,00fh,01fh,01fh,00fh,083h,01fh,002h,00fh	; 800d  ................
	defb 000h,0f0h,086h,0f8h,001h,0f0h,0f0h,083h,0e0h,019h,0c0h,000h,000h,001h,003h,003h	; 801d  ................
	defb 002h,004h,004h,008h,00ch,007h,000h,007h,004h,004h,00fh,000h,0f0h,080h,080h,0f8h	; 802d  ................
	defb 038h,000h,0c0h,0c0h,082h,000h,005h,080h,000h,000h,0c0h,000h,00fh,086h,01fh,001h	; 803d  8...............
	defb 00fh,00fh,083h,007h,00bh,003h,000h,000h,080h,0c0h,0c0h,0e0h,0f0h,0f0h,0f8h,0f8h	; 804d  ................
	defb 0f0h,083h,0f8h,009h,0f0h,000h,00fh,001h,001h,01fh,01ch,000h,003h,003h,082h,000h	; 805d  ................
	defb 013h,001h,000h,000h,003h,000h,000h,080h,0c0h,0c0h,040h,020h,020h,010h,030h,0e0h	; 806d  ..........@  .0.
	defb 000h,0e0h,020h,020h,0f0h,083h,00fh,005h,01fh,03fh,03eh,07eh,07ch,03eh,085h,000h	; 807d  ..  .....?>~|>..
	defb 003h,0e0h,0f0h,078h,03ch,084h,03eh,000h,01fh,085h,000h,000h,00fh,082h,00eh,001h	; 808d  ...x<.>.........
	defb 001h,001h,082h,000h,000h,03eh,085h,000h,005h,0e0h,0e0h,070h,038h,002h,002h,082h	; 809d  .....>.....p8...
	defb 000h,000h,01fh,085h,000h,003h,007h,00fh,01eh,03ch,084h,07ch,000h,0f8h,085h,000h	; 80ad  .........<.|....
	defb 083h,0f0h,005h,0f8h,0fch,07ch,07eh,03eh,07ch,085h,000h,005h,007h,007h,00eh,01ch	; 80bd  .....|~>|.......
	defb 040h,040h,082h,000h,000h,0f8h,085h,000h,000h,0f0h,082h,070h,001h,080h,080h,082h	; 80cd  @@.........p....
	defb 000h,000h,07ch,085h,000h,009h,007h,007h,01fh,07fh,0ffh,0feh,0f8h,070h,060h,020h	; 80dd  ..|..........p` 
	defb 085h,000h,003h,0f0h,0f8h,0bch,09eh,084h,01fh,000h,00fh,085h,000h,009h,007h,007h	; 80ed  ................
	defb 00fh,006h,001h,082h,080h,040h,040h,020h,085h,000h,005h,0f0h,070h,038h,01ch,001h	; 80fd  .....@@ ....p8..
	defb 001h,082h,000h,000h,00fh,085h,000h,003h,00fh,01fh,03dh,079h,084h,0f8h,000h,0f0h	; 810d  ..........=y....
	defb 085h,000h,009h,0e0h,0e0h,0f8h,0feh,0ffh,07fh,01fh,00eh,006h,004h,085h,000h,005h	; 811d  ................
	defb 00fh,00eh,01ch,038h,080h,080h,082h,000h,000h,0f0h,085h,000h,009h,0e0h,0e0h,0f0h	; 812d  ...8............
	defb 060h,080h,041h,001h,002h,002h,004h,085h,000h,003h,003h,003h,001h,001h,082h,01fh	; 813d  `.A.............
	defb 002h,00fh,00fh,007h,085h,000h,084h,0f8h,004h,0f0h,0f0h,0e0h,0c0h,0c0h,085h,000h	; 814d  ................
	defb 009h,003h,003h,001h,000h,000h,010h,010h,008h,008h,007h,085h,000h,082h,0f0h,006h	; 815d  ................
	defb 030h,010h,010h,020h,040h,000h,0c0h,085h,000h,084h,01fh,004h,00fh,00fh,007h,003h	; 816d  0.. @...........
	defb 003h,085h,000h,003h,0c0h,0c0h,080h,080h,082h,0f8h,002h,0f0h,0f0h,0e0h,085h,000h	; 817d  ................
	defb 082h,00fh,006h,00ch,008h,008h,004h,002h,000h,003h,085h,000h,009h,0c0h,0c0h,080h	; 818d  ................
	defb 000h,000h,008h,008h,010h,010h,0e0h,085h,000h,082h,03fh,005h,03eh,0feh,0feh,0fch	; 819d  ..........?.>...
	defb 070h,020h,086h,000h,009h,0c0h,0e0h,0f0h,0fch,07eh,07eh,03eh,01fh,01fh,00fh,085h	; 81ad  p .......~~>....
	defb 000h,008h,03fh,03dh,00dh,000h,002h,002h,080h,040h,020h,086h,000h,005h,0c0h,0c0h	; 81bd  ..?=.....@ .....
	defb 0e0h,0f4h,002h,002h,082h,000h,000h,00fh,085h,000h,009h,003h,007h,00fh,03fh,07eh	; 81cd  ..............?~
	defb 07eh,07ch,0f8h,0f8h,0f0h,085h,000h,082h,0fch,005h,07ch,07fh,07fh,03fh,00eh,004h	; 81dd  ~|........|..?..
	defb 086h,000h,005h,003h,003h,007h,02fh,040h,040h,082h,000h,000h,0f0h,085h,000h,008h	; 81ed  ....../@@.......
	defb 0fch,0bch,0b0h,000h,040h,040h,001h,002h,004h,086h,000h,008h,00fh,007h,003h,001h	; 81fd  ....@@..........
	defb 003h,007h,003h,001h,001h,086h,000h,009h,0e0h,0f0h,0f8h,0fch,0fch,0f8h,0f8h,0f0h	; 820d  ................
	defb 0f0h,0f8h,085h,000h,002h,00fh,007h,003h,082h,000h,002h,002h,001h,001h,086h,000h	; 821d  ................
	defb 009h,0c0h,0e0h,0f0h,038h,004h,008h,008h,000h,000h,0f8h,085h,000h,009h,007h,00fh	; 822d  ....8...........
	defb 01fh,03fh,03fh,01fh,01fh,00fh,00fh,01fh,085h,000h,008h,0f0h,0e0h,0c0h,080h,0c0h	; 823d  .??.............
	defb 0e0h,0c0h,080h,080h,086h,000h,009h,003h,007h,00fh,01ch,020h,010h,010h,000h,000h	; 824d  ........... ....
	defb 01fh,085h,000h,002h,0f0h,0e0h,0c0h,082h,000h,002h,040h,080h,080h,086h,000h,009h	; 825d  ..........@.....
	defb 007h,003h,001h,000h,000h,001h,001h,003h,003h,001h,085h,000h,009h,0e0h,0e0h,0f0h	; 826d  ................
	defb 0f0h,0f8h,0f8h,0f0h,0f0h,0e0h,0f0h,085h,000h,002h,007h,003h,001h,084h,000h,001h	; 827d  ................
	defb 002h,001h,085h,000h,005h,0c0h,0c0h,0e0h,0e0h,018h,008h,082h,000h,000h,0f0h,085h	; 828d  ................
	defb 000h,009h,007h,007h,00fh,00fh,01fh,01fh,00fh,00fh,007h,00fh,085h,000h,009h,0e0h	; 829d  ................
	defb 0c0h,080h,000h,000h,080h,080h,0c0h,0c0h,080h,085h,000h,005h,003h,003h,007h,007h	; 82ad  ................
	defb 018h,010h,082h,000h,000h,00fh,085h,000h,002h,0e0h,0c0h,080h,084h,000h,001h,040h	; 82bd  ...............@
	defb 080h,085h,000h,000h,00fh,082h,0ffh,001h,07eh,057h,089h,000h,005h,03eh,0beh,0beh	; 82cd  ........~W...>..
	defb 0feh,07eh,03fh,089h,000h,005h,00eh,087h,083h,083h,040h,067h,089h,000h,005h,002h	; 82dd  .~?.......@g....
	defb 002h,000h,000h,040h,03fh,089h,000h,005h,07ch,07dh,07dh,07fh,07eh,0fch,089h,000h	; 82ed  ...@?...|}}.~...
	defb 000h,0f0h,082h,0ffh,000h,07eh,08ah,000h,005h,040h,040h,000h,000h,002h,0fch,089h	; 82fd  .....~...@@.....
	defb 000h,005h,070h,0e1h,0c1h,0c1h,002h,0e6h,089h,000h,00bh,003h,003h,001h,001h,003h	; 830d  ..p.............
	defb 007h,007h,00fh,00fh,007h,003h,001h,083h,000h,000h,0c0h,086h,0e0h,000h,0c0h,083h	; 831d  ................
	defb 080h,082h,000h,003h,003h,003h,001h,001h,083h,000h,003h,008h,004h,002h,001h,083h	; 832d  ................
	defb 000h,000h,080h,082h,0c0h,003h,040h,000h,020h,020h,083h,000h,000h,080h,082h,000h	; 833d  ......@.  ......
	defb 000h,003h,086h,007h,000h,003h,083h,001h,082h,000h,00bh,0c0h,0c0h,080h,080h,0c0h	; 834d  ................
	defb 0e0h,0e0h,0f0h,0f0h,0e0h,0c0h,080h,083h,000h,000h,001h,082h,003h,003h,002h,000h	; 835d  ................
	defb 004h,004h,083h,000h,000h,001h,082h,000h,003h,0c0h,0c0h,080h,080h,083h,000h,003h	; 836d  ................
	defb 010h,020h,040h,080h,083h,000h,005h,003h,001h,001h,0ffh,07eh,03fh,084h,00fh,000h	; 837d  . @........~?...
	defb 007h,083h,000h,005h,0f8h,0f9h,0ffh,0ffh,07fh,00fh,084h,080h,000h,0c0h,084h,000h	; 838d  ................
	defb 004h,001h,001h,0fdh,07ch,03eh,084h,000h,000h,007h,083h,000h,007h,018h,0e1h,0c1h	; 839d  ....|>..........
	defb 0c1h,001h,001h,080h,080h,082h,000h,000h,0c0h,083h,000h,005h,01fh,09fh,0ffh,0ffh	; 83ad  ................
	defb 0feh,0f0h,084h,001h,000h,003h,083h,000h,005h,0c0h,080h,080h,0ffh,07eh,0fch,084h	; 83bd  .............~..
	defb 0f0h,000h,0e0h,083h,000h,007h,018h,087h,083h,083h,080h,080h,001h,001h,082h,000h	; 83cd  ................
	defb 000h,003h,084h,000h,004h,080h,080h,0bfh,03eh,07ch,084h,000h,000h,0e0h,086h,000h	; 83dd  ........>|......
	defb 001h,00eh,07fh,082h,0ffh,001h,0e1h,0c0h,089h,000h,005h,080h,0f8h,0f8h,0f0h,0e0h	; 83ed  ................
	defb 0c0h,088h,000h,006h,006h,008h,078h,0f8h,0f8h,0e0h,0c0h,08ah,000h,004h,008h,018h	; 83fd  ......x.........
	defb 030h,060h,0c0h,089h,000h,005h,001h,01fh,01fh,00fh,007h,003h,088h,000h,001h,070h	; 840d  0`.............p
	defb 0feh,082h,0ffh,001h,087h,003h,08ah,000h,004h,010h,018h,00ch,006h,003h,088h,000h	; 841d  ................
	defb 006h,060h,010h,01eh,01fh,01fh,007h,003h,087h,000h,083h,003h,002h,0f0h,0f8h,0fch	; 842d  .`..............
	defb 085h,07ch,001h,03eh,003h,083h,0ffh,000h,08eh,08ch,000h,082h,003h,005h,0e0h,0f0h	; 843d  .|.>............
	defb 0f8h,078h,004h,004h,082h,000h,002h,03eh,001h,031h,082h,0c1h,000h,080h,089h,000h	; 844d  .x.....>.1......
	defb 000h,0c0h,083h,0ffh,000h,071h,08bh,000h,083h,0c0h,002h,00fh,01fh,03fh,085h,03eh	; 845d  .....q.......?.>
	defb 002h,07ch,080h,08ch,082h,083h,000h,001h,08ch,000h,082h,0c0h,005h,007h,00fh,01fh	; 846d  .|..............
	defb 01eh,020h,020h,082h,000h,001h,07ch	; 847d

; ----------------------------------------------------------------------
; DATOS sprites_comprimidos: Los disparos, los destellos y los cursores
;   0x8484..0x87ef  (875 bytes)
DATA_sprites_comprimidos:
	defb 0a0h,005h,06bh,003h,091h,000h,084h,080h,001h,0c0h,0c0h,082h,0e0h,000h,080h,08bh	; 8484  ..k.............
	defb 000h,003h,001h,001h,002h,002h,085h,000h,004h,020h,020h,040h,040h,080h,082h,0c0h	; 8494  .........  @@...
	defb 08dh,000h,002h,001h,003h,005h,087h,000h,003h,008h,010h,020h,040h,083h,080h,08bh	; 84a4  ........... @...
	defb 000h,003h,001h,007h,01fh,006h,089h,000h,002h,018h,060h,080h,08eh,000h,002h,01fh	; 84b4  ..........`.....
	defb 00fh,00eh,08ch,000h,001h,0fch,080h,08bh,000h,003h,018h,006h,007h,007h,08dh,000h	; 84c4  ................
	defb 002h,080h,060h,018h,088h,000h,003h,008h,004h,00eh,00fh,08fh,000h,003h,080h,040h	; 84d4  ..`............@
	defb 020h,010h,086h,000h,004h,002h,002h,007h,007h,003h,08eh,000h,005h,080h,080h,040h	; 84e4   ..............@
	defb 040h,020h,020h,08bh,000h,003h,001h,001h,002h,002h,085h,000h,005h,020h,020h,070h	; 84f4  @  ..........  p
	defb 070h,0e0h,080h,08fh,000h,002h,001h,002h,004h,087h,000h,004h,008h,010h,038h,078h	; 8504  p.............8x
	defb 080h,08eh,000h,002h,001h,006h,018h,08ah,000h,003h,018h,060h,0e0h,0e0h,08dh,000h	; 8514  ...........`....
	defb 000h,01fh,08eh,000h,002h,0fch,0f8h,038h,08ah,000h,002h,018h,006h,001h,08eh,000h	; 8524  .......8........
	defb 003h,080h,0e0h,0f8h,060h,087h,000h,003h,008h,004h,002h,001h,08fh,000h,003h,080h	; 8534  ....`...........
	defb 0c0h,0e0h,0d0h,086h,000h,004h,002h,002h,001h,001h,000h,082h,001h,08bh,000h,005h	; 8544  ................
	defb 080h,080h,0c0h,0c0h,020h,020h,089h,000h,001h,001h,001h,082h,003h,085h,000h,08ah	; 8554  ....  ..........
	defb 080h,094h,000h,08ah,080h,08bh,000h,003h,001h,001h,002h,002h,085h,000h,005h,020h	; 8564  ............... 
	defb 020h,040h,040h,080h,080h,08fh,000h,002h,001h,002h,004h,087h,000h,004h,008h,010h	; 8574   @@.............
	defb 020h,040h,080h,08eh,000h,002h,001h,006h,018h,08ah,000h,002h,018h,060h,080h,08eh	; 8584   @...........`..
	defb 000h,000h,01fh,08eh,000h,000h,0fch,08ch,000h,002h,018h,006h,001h,08eh,000h,002h	; 8594  ................
	defb 080h,060h,018h,088h,000h,003h,008h,004h,002h,001h,08fh,000h,003h,080h,040h,020h	; 85a4  .`............@ 
	defb 010h,086h,000h,003h,002h,002h,001h,001h,08fh,000h,005h,080h,080h,040h,040h,020h	; 85b4  .............@@ 
	defb 020h,09ah,000h,001h,0c0h,0c0h,08ch,000h,002h,001h,000h,001h,08ch,000h,002h,060h	; 85c4   ..............`
	defb 080h,060h,085h,000h,03fh,003h,00fh,036h,073h,05ch,0eeh,0d4h,0feh,01ah,0ech,0fah	; 85d4  .`..?..6s\......
	defb 04eh,03ah,037h,01ah,007h,0a0h,0a8h,0ech,0cch,0dah,0d7h,0beh,063h,03eh,0dbh,0afh	; 85e4  N:7.........c>..
	defb 0b4h,0eeh,074h,048h,0c0h,004h,010h,049h,044h,025h,011h,04bh,001h,0e5h,013h,005h	; 85f4  ..tH...ID%.K....
	defb 031h,045h,008h,012h,000h,040h,050h,012h,032h,024h,028h,041h,09ch,0c1h,024h,050h	; 8604  1E...@P.2$(A..$P
	defb 04ah,010h,088h,0a4h,020h,083h,000h,002h,006h,00fh,00fh,082h,01fh,003h,00fh,00fh	; 8614  J... ...........
	defb 007h,001h,085h,000h,002h,030h,0f8h,0f8h,082h,0fch,003h,0f8h,0f8h,0f0h,0c0h,084h	; 8624  .....0..........
	defb 000h,003h,001h,007h,00fh,00fh,082h,01fh,003h,00fh,00fh,007h,001h,084h,000h,003h	; 8634  ................
	defb 080h,080h,0e8h,0f8h,082h,0fch,003h,0f8h,0f8h,0f0h,0c0h,084h,000h,003h,001h,007h	; 8644  ................
	defb 00fh,00fh,082h,01fh,003h,00fh,00fh,007h,001h,084h,000h,003h,0c0h,0c0h,0e0h,0f0h	; 8654  ................
	defb 082h,0fch,003h,0f8h,0f8h,0f0h,0c0h,084h,000h,003h,001h,007h,00fh,00fh,082h,01fh	; 8664  ................
	defb 003h,00fh,00fh,007h,001h,084h,000h,00ah,0c0h,0f0h,0e0h,0f0h,0f0h,0fch,0fch,0f8h	; 8674  ................
	defb 0f8h,0f0h,0c0h,084h,000h,003h,001h,007h,00fh,00fh,082h,01fh,003h,00fh,00fh,007h	; 8684  ................
	defb 001h,084h,000h,003h,0c0h,0f0h,0f8h,0f8h,082h,0f0h,003h,0f8h,0f8h,0f0h,0c0h,084h	; 8694  ................
	defb 000h,003h,001h,007h,00fh,00fh,082h,01fh,003h,00fh,00fh,007h,001h,084h,000h,00ah	; 86a4  ................
	defb 0c0h,0f0h,0f8h,0f8h,0fch,0fch,0f0h,0f0h,0e0h,0f0h,0c0h,084h,000h,003h,001h,007h	; 86b4  ................
	defb 00fh,00fh,082h,01fh,003h,00fh,00fh,007h,001h,084h,000h,003h,0c0h,0f0h,0f8h,0f8h	; 86c4  ................
	defb 082h,0fch,003h,0f0h,0e0h,0c0h,0c0h,084h,000h,003h,001h,007h,00fh,00fh,082h,01fh	; 86d4  ................
	defb 003h,00fh,00fh,007h,001h,084h,000h,003h,0c0h,0f0h,0f8h,0f8h,082h,0fch,003h,0f8h	; 86e4  ................
	defb 0e8h,080h,080h,084h,000h,003h,001h,007h,00fh,00fh,082h,01fh,002h,00fh,00fh,006h	; 86f4  ................
	defb 085h,000h,003h,0c0h,0f0h,0f8h,0f8h,082h,0fch,002h,0f8h,0f8h,030h,085h,000h,003h	; 8704  ............0...
	defb 001h,007h,00fh,00fh,082h,01fh,001h,00fh,00bh,086h,000h,003h,0c0h,0f0h,0f8h,0f8h	; 8714  ................
	defb 082h,0fch,003h,0f8h,0f8h,0f0h,0c0h,084h,000h,003h,001h,007h,00fh,00fh,082h,01fh	; 8724  ................
	defb 003h,007h,003h,001h,001h,084h,000h,003h,0c0h,0f0h,0f8h,0f8h,082h,0fch,003h,0f8h	; 8734  ................
	defb 0f8h,0f0h,0c0h,084h,000h,00ah,001h,007h,00fh,00fh,01fh,01fh,007h,007h,003h,007h	; 8744  ................
	defb 001h,084h,000h,003h,0c0h,0f0h,0f8h,0f8h,082h,0fch,003h,0f8h,0f8h,0f0h,0c0h,084h	; 8754  ................
	defb 000h,003h,001h,007h,00fh,00fh,082h,007h,003h,00fh,00fh,007h,001h,084h,000h,003h	; 8764  ................
	defb 0c0h,0f0h,0f8h,0f8h,082h,0fch,003h,0f8h,0f8h,0f0h,0c0h,084h,000h,00ah,001h,007h	; 8774  ................
	defb 003h,007h,007h,01fh,01fh,00fh,00fh,007h,001h,084h,000h,003h,0c0h,0f0h,0f8h,0f8h	; 8784  ................
	defb 082h,0fch,003h,0f8h,0f8h,0f0h,0c0h,084h,000h,003h,001h,001h,003h,007h,082h,01fh	; 8794  ................
	defb 003h,00fh,00fh,007h,001h,084h,000h,003h,0c0h,0f0h,0f8h,0f8h,082h,0fch,003h,0f8h	; 87a4  ................
	defb 0f8h,0f0h,0c0h,086h,000h,001h,00bh,00fh,082h,01fh,003h,00fh,00fh,007h,001h,084h	; 87b4  ................
	defb 000h,003h,0c0h,0f0h,0f8h,0f8h,082h,0fch,003h,0f8h,0f8h,0f0h,0c0h,084h,000h,003h	; 87c4  ................
	defb 001h,007h,00fh,00fh,082h,01fh,003h,00fh,00fh,007h,001h,084h,000h,003h,0c0h,0f0h	; 87d4  ................
	defb 0f8h,0f8h,082h,0fch,006h,0f8h,0f8h,0f0h,0c0h,000h,000h	; 87e4  ...........

; ----------------------------------------------------------------------
; DATOS escena_secreta_3: Sus opciones, su campo y sus caracteres, comprimidos
;   0x87ef..0x8b32  (835 bytes)
DATA_escena_secreta_3:
	defb 000h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 87ef  ................
	defb 043h,003h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,001h	; 87ff  C...............
	defb 030h,005h,023h,003h,01fh,050h,016h,000h,0c8h,000h,0ffh,0ffh,000h,0b4h,016h,000h	; 880f  0.#..P..........
	defb 0c8h,0ffh,000h,000h,0ffh,0d7h,0e8h,0e9h,0eah,0ebh,0fch,000h,000h,0ffh,0ffh,000h	; 881f  ................
	defb 0ffh,000h,0ffh,000h,0ffh,0e2h,000h,083h,0e3h,091h,000h,083h,0e3h,085h,000h,083h	; 882f  ................
	defb 0e3h,091h,000h,083h,0e3h,085h,000h,083h,0e3h,091h,000h,083h,0e3h,085h,000h,083h	; 883f  ................
	defb 0e3h,091h,000h,083h,0e3h,085h,000h,083h,0e3h,091h,000h,083h,0e3h,085h,000h,083h	; 884f  ................
	defb 0e3h,087h,000h,001h,0e3h,0e3h,087h,000h,083h,0e3h,085h,000h,083h,0e3h,087h,000h	; 885f  ................
	defb 001h,0e3h,0e3h,087h,000h,083h,0e3h,085h,000h,083h,0e3h,084h,000h,007h,0e3h,000h	; 886f  ................
	defb 000h,0e3h,0e3h,000h,000h,0e3h,084h,000h,083h,0e3h,085h,000h,083h,0e3h,011h,000h	; 887f  ................
	defb 000h,0dfh,000h,000h,0e3h,0e0h,000h,0e3h,0e3h,000h,0dfh,0e3h,000h,000h,0e0h,000h	; 888f  ................
	defb 000h,083h,0e3h,082h,000h,082h,0e4h,083h,0e3h,011h,0e4h,0dch,0e2h,0e4h,0e4h,0e3h	; 889f  ................
	defb 0e1h,0dch,0e3h,0e3h,0dch,0e2h,0e3h,0e4h,0e4h,0e1h,0dch,0e4h,083h,0e3h,082h,0e4h	; 88af  ................
	defb 082h,0e6h,083h,0e3h,004h,0e6h,0e6h,0ddh,0dbh,0deh,082h,0e6h,001h,0e3h,0e3h,082h	; 88bf  ................
	defb 0e6h,004h,0ddh,0dbh,0deh,0e6h,0e6h,083h,0e3h,082h,0e6h,082h,0e5h,083h,0e3h,091h	; 88cf  ................
	defb 0e5h,083h,0e3h,085h,0e5h,083h,0e3h,091h,0e5h,083h,0e3h,082h,0e5h,004h,0d7h,0ebh	; 88df  ................
	defb 0ech,0edh,0d8h,087h,0e6h,004h,0d7h,0ebh,0ech,0edh,0d8h,088h,0e6h,00ah,0d7h,0ebh	; 88ef  ................
	defb 0ech,0edh,0d8h,0eeh,0efh,0f0h,0f1h,0f2h,0dah,085h,0e6h,006h,0d9h,0eeh,0efh,0f0h	; 88ff  ................
	defb 0f1h,0f2h,0dah,086h,0e6h,00bh,0d9h,0eeh,0efh,0f0h,0f1h,0f2h,0f4h,0f5h,0f6h,0f7h	; 890f  ................
	defb 0f8h,0f9h,085h,0fah,006h,0f3h,0f4h,0f5h,0f6h,0f7h,0f8h,0f9h,086h,0fah,005h,0f3h	; 891f  ................
	defb 0f4h,0f5h,0f6h,0f7h,0f8h,09fh,0fah,082h,0ffh,004h,0feh,0f8h,0e0h,0c0h,080h,082h	; 892f  ................
	defb 0ffh,023h,080h,0e0h,0f8h,0fch,0feh,0ffh,0feh,0fch,0f8h,0f0h,0e0h,0c0h,080h,0ffh	; 893f  .#..............
	defb 07fh,03fh,01fh,00fh,007h,003h,001h,07eh,060h,003h,07eh,0c3h,07eh,07eh,000h,000h	; 894f  .?.....~`.~.~~..
	defb 0ffh,000h,000h,0ffh,0e7h,0c3h,082h,0ffh,004h,001h,003h,007h,007h,001h,082h,0ffh	; 895f  ................
	defb 005h,080h,0c0h,0e0h,0e0h,080h,0ffh,086h,0f0h,003h,00fh,00fh,0f0h,00fh,082h,0f0h	; 896f  ................
	defb 082h,00fh,01ah,0f0h,00fh,0f0h,000h,0ffh,000h,0ffh,0f0h,00fh,0f0h,00fh,000h,0ffh	; 897f  ................
	defb 000h,0ffh,0f0h,000h,01fh,0fch,078h,000h,00fh,0f0h,000h,0ffh,000h,000h,093h,0ffh	; 898f  ......x.........
	defb 086h,000h,020h,0ffh,018h,03ch,07eh,018h,018h,07eh,03ch,018h,03ch,018h,0bdh,0a5h	; 899f  .. ..<~..~<.<...
	defb 0a5h,0bdh,018h,03ch,0ffh,07eh,03ch,018h,018h,03ch,07eh,0ffh,0feh,0f0h,080h,007h	; 89af  ...<.~<..<~.....
	defb 0e0h,018h,0ffh,0ffh,082h,000h,00fh,0c0h,03fh,000h,0ffh,0ffh,07fh,00fh,001h,001h	; 89bf  ........?.......
	defb 0feh,003h,0f8h,0e0h,03fh,00fh,003h,087h,0ffh,001h,000h,0c0h,082h,0f0h,001h,0ffh	; 89cf  ....?...........
	defb 0fch,085h,000h,000h,080h,082h,000h,000h,003h,082h,00fh,002h,003h,00fh,03fh,084h	; 89df  ..............?.
	defb 0ffh,002h,0c0h,0f0h,0fch,084h,0ffh,083h,000h,009h,0c0h,0f0h,0fch,0ffh,01fh,01fh	; 89ef  ................
	defb 03fh,03fh,07fh,07fh,089h,0ffh,007h,0f8h,0f8h,0fch,003h,001h,001h,000h,000h,082h	; 89ff  ??..............
	defb 0ffh,007h,000h,003h,00fh,03fh,0ffh,0fch,0f0h,0c0h,08dh,0ffh,00ch,07eh,03ch,018h	; 8a0f  .....?.......~<.
	defb 018h,03ch,07eh,0ffh,07eh,07eh,03ch,018h,018h,03ch,083h,07eh,016h,03ch,0fbh,0d1h	; 8a1f  .<~.~~<..<.~.<..
	defb 080h,000h,000h,03eh,01fh,00fh,01fh,00fh,00fh,01fh,01fh,07ch,0fch,0f8h,0f0h,0f0h	; 8a2f  ...>.......|....
	defb 0f8h,0fch,078h,0c0h,086h,0c9h,002h,0c0h,0c9h,0c9h,084h,08ch,000h,0c0h,08eh,0c5h	; 8a3f  ..x.............
	defb 012h,09ch,0b9h,089h,085h,057h,075h,075h,07ch,02ch,020h,02ch,02ch,020h,028h,025h	; 8a4f  .....Wuu|, ,, (%
	defb 020h,0c0h,0c0h,09ch,083h,05ch,003h,0c5h,0c0h,0c0h,08ch,083h,05ch,000h,0c5h,082h	; 8a5f   ....\......\...
	defb 0a0h,028h,0b0h,0a0h,0a0h,0b0h,00ah,0a0h,00ah,0a0h,00ah,00ah,00bh,0a0h,0b0h,0ach	; 8a6f  .(..............
	defb 02ah,0ach,0cah,002h,02bh,0a2h,020h,0ach,02ah,0bch,0cah,002h,02bh,0a2h,020h,0abh	; 8a7f  *...+. .*...+. .
	defb 02ah,0abh,0abh,0bah,02ah,0bah,0bah,02ch,020h,02ch,02ch,08bh,020h,087h,0c0h,086h	; 8a8f  *...*.., ,,. ...
	defb 000h,000h,040h,082h,0f0h,001h,0fbh,0abh,082h,0a0h,008h,0d0h,080h,0d0h,0d8h,0d8h	; 8a9f  ..@.............
	defb 0d0h,080h,0d0h,070h,082h,075h,082h,045h,000h,040h,082h,0c9h,00ch,0b9h,09bh,0b9h	; 8aaf  ...p.u.E.@......
	defb 098h,098h,089h,0c9h,0c9h,0b9h,09bh,089h,098h,098h,082h,0c9h,007h,089h,098h,089h	; 8abf  ................
	defb 098h,098h,095h,095h,085h,082h,058h,001h,057h,057h,082h,098h,082h,058h,003h,057h	; 8acf  ......X.WW...X.W
	defb 057h,098h,098h,082h,058h,003h,078h,057h,057h,098h,084h,058h,001h,057h,057h,082h	; 8adf  W...X.xWW..X.WW.
	defb 058h,084h,050h,086h,0c5h,000h,0c0h,086h,0c5h,000h,0c0h,085h,075h,089h,070h,082h	; 8aef  X.P.........u.p.
	defb 075h,082h,057h,001h,0c7h,0c7h,082h,05ch,083h,0c5h,000h,0c0h,082h,05ch,08ch,0c0h	; 8aff  u.W....\.....\..
	defb 000h,0e0h,082h,0e7h,082h,057h,001h,050h,0e0h,082h,0e7h,082h,057h,003h,050h,0e0h	; 8b0f  .....W.P....W.P.
	defb 0e7h,0e7h,084h,070h,082h,0e0h,001h,070h,070h,082h,050h,082h,0e0h,001h,070h,070h	; 8b1f  ...p...pp.P...pp
	defb 082h,050h,000h	; 8b2f

; ----------------------------------------------------------------------
; DATOS escena_secreta_4: Sus opciones, su campo y sus caracteres, comprimidos
;   0x8b32..0x8c80  (334 bytes)
DATA_escena_secreta_4:
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8b32  ................
	defb 04eh,001h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,000h	; 8b42  N...............
	defb 0a0h,002h,02eh,001h,01fh,010h,096h,000h,0c8h,000h,0ffh,000h,0ffh,0f0h,096h,000h	; 8b52  ................
	defb 0c8h,0ffh,000h,0ffh,000h,0f7h,0f8h,0f9h,0fah,0fbh,0fch,000h,000h,0ffh,0ffh,000h	; 8b62  ................
	defb 0ffh,000h,0ffh,000h,0ffh,08ch,000h,085h,0fah,096h,000h,082h,0fah,085h,000h,082h	; 8b72  ................
	defb 0fah,092h,000h,000h,0fah,08bh,000h,000h,0fah,090h,000h,000h,0fah,085h,000h,000h	; 8b82  ................
	defb 0fah,083h,000h,003h,0f9h,000h,000h,0fah,08eh,000h,000h,0fah,086h,000h,009h,0fah	; 8b92  ................
	defb 000h,000h,0f8h,000h,000h,0f8h,000h,000h,0fah,08dh,000h,000h,0fah,086h,000h,000h	; 8ba2  ................
	defb 0fah,082h,000h,000h,0f9h,083h,000h,000h,0fah,08dh,000h,000h,0fah,086h,000h,000h	; 8bb2  ................
	defb 0fah,087h,000h,000h,0fah,08ch,000h,000h,0fah,082h,000h,08ah,0fah,083h,000h,000h	; 8bc2  ................
	defb 0fah,08bh,000h,000h,0fah,087h,000h,000h,0fah,088h,000h,000h,0fah,08bh,000h,000h	; 8bd2  ................
	defb 0fah,087h,000h,000h,0fah,088h,000h,000h,0fah,08bh,000h,000h,0fah,084h,000h,006h	; 8be2  ................
	defb 0fah,000h,000h,0fah,000h,000h,0fah,085h,000h,000h,0fah,08bh,000h,000h,0fah,084h	; 8bf2  ................
	defb 000h,006h,0fah,000h,000h,0fah,000h,000h,0fah,085h,000h,000h,0fah,08bh,000h,000h	; 8c02  ................
	defb 0fah,083h,000h,000h,0fah,082h,000h,000h,0fah,082h,000h,000h,0fah,084h,000h,000h	; 8c12  ................
	defb 0fah,08ch,000h,000h,0fah,082h,000h,000h,0fah,082h,000h,000h,0fah,082h,000h,000h	; 8c22  ................
	defb 0fah,083h,000h,000h,0fah,08dh,000h,003h,0fah,000h,000h,0fah,083h,000h,000h,0fah	; 8c32  ................
	defb 083h,000h,000h,0fah,082h,000h,000h,0fah,08dh,000h,003h,0fah,000h,000h,0fah,083h	; 8c42  ................
	defb 000h,000h,0fah,083h,000h,000h,0fah,082h,000h,000h,0fah,08eh,000h,000h,0fbh,085h	; 8c52  ................
	defb 000h,000h,0fah,086h,000h,000h,0fbh,090h,000h,000h,0fbh,08bh,000h,000h,0fbh,092h	; 8c62  ................
	defb 000h,082h,0fch,085h,000h,082h,0fch,096h,000h,085h,0fah,08ch,000h,000h	; 8c72  ..............

; ----------------------------------------------------------------------
; DATOS escena_secreta_2: Sus opciones, su campo y sus caracteres, comprimidos
;   0x8c80..0x8f74  (756 bytes)
DATA_escena_secreta_2:
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8c80  ................
	defb 0f4h,002h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,001h	; 8c90  ................
	defb 060h,004h,0d4h,002h,02eh,020h,07eh,000h,0c8h,000h,0ffh,000h,0ffh,0dch,05eh,000h	; 8ca0  `.... ~.......^.
	defb 0c8h,0ffh,000h,0ffh,000h,0e4h,0eeh,0efh,0f0h,0f6h,0fch,000h,000h,0ffh,0ffh,000h	; 8cb0  ................
	defb 0ffh,000h,0ffh,000h,0ffh,0edh,0ech,0edh,0ech,0edh,0ech,0edh,0ech,0edh,0ech,0edh	; 8cc0  ................
	defb 0ech,0edh,0ech,0efh,082h,000h,00fh,0efh,0ech,0edh,0ech,0edh,0ech,0edh,0ech,0edh	; 8cd0  ................
	defb 0ech,0edh,0ech,0edh,0ech,0e9h,0e6h,09bh,000h,003h,0ech,0edh,0e8h,0e5h,09bh,000h	; 8ce0  ................
	defb 003h,0edh,0ech,0e7h,0e4h,08dh,000h,000h,0eeh,08ch,000h,005h,0ech,0edh,0f5h,0f4h	; 8cf0  ................
	defb 0f5h,0f4h,089h,000h,000h,0f1h,082h,0f2h,000h,0f0h,08ah,000h,003h,0edh,0ech,0ech	; 8d00  ................
	defb 0edh,08dh,000h,007h,0eah,000h,000h,0f5h,0f4h,0f5h,0f4h,0f5h,085h,000h,003h,0ech	; 8d10  ................
	defb 0edh,0edh,0ech,08dh,000h,000h,0eah,08ch,000h,003h,0edh,0ech,0ech,0edh,086h,000h	; 8d20  ................
	defb 007h,0f4h,0f5h,0f4h,0f5h,0f4h,000h,000h,0eah,08ch,000h,003h,0ech,0edh,0edh,0ech	; 8d30  ................
	defb 08dh,000h,000h,0eah,086h,000h,009h,0f5h,0f4h,0f5h,0f4h,000h,000h,0edh,0ech,0ech	; 8d40  ................
	defb 0edh,08dh,000h,000h,0eah,082h,000h,001h,0f9h,0f6h,087h,000h,00ah,0ech,0edh,0edh	; 8d50  ................
	defb 0ech,000h,000h,0f5h,0f4h,0f5h,0f4h,0f5h,086h,000h,000h,0eah,082h,000h,001h,0f8h	; 8d60  ................
	defb 0f7h,087h,000h,003h,0e9h,0e6h,0ech,0edh,089h,000h,00ah,0f9h,0f6h,000h,000h,0eah	; 8d70  ................
	defb 000h,000h,0f5h,0f4h,0f5h,0f4h,086h,000h,003h,0e8h,0e5h,0edh,0ech,089h,000h,004h	; 8d80  ................
	defb 0f8h,0f7h,000h,000h,0eah,08ch,000h,003h,0e7h,0e4h,0ech,0edh,087h,000h,006h,0f4h	; 8d90  ................
	defb 0f5h,0f4h,0f5h,000h,000h,0eah,088h,000h,007h,0f4h,0f5h,0f4h,0f5h,0f4h,0f5h,0edh	; 8da0  ................
	defb 0ech,08dh,000h,000h,0eah,08ch,000h,003h,0edh,0ech,0ech,0edh,08dh,000h,000h,0eah	; 8db0  ................
	defb 08ch,000h,004h,0ech,0edh,0f5h,0f4h,0f5h,08ch,000h,000h,0eah,08ch,000h,006h,0edh	; 8dc0  ................
	defb 0ech,0f4h,0f5h,0f4h,0f5h,0f4h,08ah,000h,000h,0eah,084h,000h,001h,0f9h,0f6h,085h	; 8dd0  ................
	defb 000h,008h,0ech,0edh,0f5h,0f4h,0f5h,0f4h,0f5h,0f4h,0f5h,088h,000h,000h,0eah,084h	; 8de0  ................
	defb 000h,001h,0f8h,0f7h,085h,000h,023h,0edh,0ech,0f4h,0f5h,0f4h,0f5h,0f4h,0f5h,0f4h	; 8df0  ......#.........
	defb 0f5h,0f4h,0fbh,0f3h,0ebh,0f3h,0fah,000h,000h,0eah,000h,000h,0fbh,0f3h,0ebh,0f3h	; 8e00  ................
	defb 0ebh,0f3h,0ebh,0fah,0f5h,0f4h,0f5h,0f4h,0f5h,000h,083h,082h,0bbh,006h,083h,0ffh	; 8e10  ................
	defb 000h,049h,083h,0ffh,083h,082h,0bbh,001h,083h,000h,082h,0ffh,005h,00fh,0f7h,09bh	; 8e20  .I..............
	defb 0adh,000h,0c1h,082h,0ddh,006h,0c1h,0ffh,000h,092h,0c1h,0ffh,0c1h,082h,0ddh,001h	; 8e30  ................
	defb 0c1h,000h,082h,0ffh,003h,0f0h,0efh,0d9h,0b5h,087h,0dfh,008h,0ffh,000h,0ffh,021h	; 8e40  ...............!
	defb 021h,0ffh,000h,0ffh,000h,085h,0ffh,001h,000h,010h,085h,0efh,010h,010h,018h,03ch	; 8e50  !..............<
	defb 07eh,018h,018h,07eh,03ch,018h,03ch,018h,0bdh,0a5h,0a5h,0bdh,018h,03ch,085h,0ffh	; 8e60  ~..~<.<......<..
	defb 001h,098h,0f8h,085h,0ffh,001h,019h,01fh,085h,0ffh,00ah,099h,0ffh,0ffh,000h,0ffh	; 8e70  ................
	defb 084h,084h,0ffh,000h,0ffh,000h,085h,0ffh,001h,000h,010h,085h,0efh,002h,010h,0fch	; 8e80  ................
	defb 0fch,082h,0feh,084h,0ffh,008h,000h,0feh,001h,001h,0fch,003h,0ffh,0ffh,000h,082h	; 8e90  ................
	defb 07fh,003h,03fh,0c0h,03fh,03fh,082h,07fh,082h,0ffh,010h,0fch,03ch,07eh,0e7h,0e7h	; 8ea0  ..?.??......<~..
	defb 07eh,03ch,0fch,03fh,03ch,07eh,0e7h,0e7h,07eh,03ch,03fh,0ffh,086h,000h,018h,0ffh	; 8eb0  ~<.?<~..~<?.....
	defb 000h,000h,080h,091h,0bbh,0ffh,000h,03fh,0e0h,0f0h,0f0h,0e0h,0e0h,0f8h,000h,0f0h	; 8ec0  .......?........
	defb 007h,00fh,00fh,007h,003h,007h,000h,007h,084h,071h,004h,074h,071h,017h,071h,074h	; 8ed0  .........q.tq.qt
	defb 084h,071h,000h,007h,082h,074h,083h,071h,000h,007h,084h,071h,004h,074h,071h,017h	; 8ee0  .q...t.q...q.tq.
	defb 071h,074h,084h,071h,000h,007h,082h,074h,083h,071h,087h,047h,001h,070h,000h,083h	; 8ef0  qt.q...t.q.G.p..
	defb 0f0h,002h,000h,040h,04fh,085h,074h,001h,040h,04fh,085h,074h,000h,040h,082h,0f0h	; 8f00  ...@O.t.@O.t.@..
	defb 001h,0fbh,0abh,082h,0a0h,007h,0d0h,080h,0d0h,0d8h,0d8h,0d0h,080h,0d0h,097h,070h	; 8f10  ...............p
	defb 001h,040h,000h,083h,0f0h,002h,000h,070h,047h,085h,0f4h,001h,040h,047h,085h,0f4h	; 8f20  .@.....pG...@G..
	defb 001h,040h,0a0h,083h,060h,000h,0a0h,083h,060h,008h,08ah,060h,006h,006h,060h,00ah	; 8f30  .@..`...`..`..`.
	defb 080h,080h,00bh,083h,080h,001h,00bh,0b0h,083h,080h,013h,0b0h,080h,080h,070h,0a0h	; 8f40  ..............p.
	defb 0a0h,0a6h,0a6h,0a0h,0a0h,040h,070h,0a0h,0a0h,0a6h,0a6h,0a0h,0a0h,040h,0abh,085h	; 8f50  .....@p......@..
	defb 076h,003h,040h,0abh,076h,076h,083h,006h,001h,040h,0a0h,085h,006h,001h,040h,0a0h	; 8f60  v.@.vv...@....@.
	defb 085h,006h,001h,040h	; 8f70

; ----------------------------------------------------------------------
; DATOS escena_secreta_1: Sus opciones, su campo y sus caracteres, comprimidos
;   0x8f74..0x9296  (802 bytes)
DATA_escena_secreta_1:
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 8f74  ................
	defb 022h,003h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,001h	; 8f84  "...............
	defb 0a0h,004h,002h,003h,023h,030h,076h,000h,0c8h,000h,0ffh,000h,0ffh,0d0h,03eh,000h	; 8f94  ....#0v.......>.
	defb 0c8h,0ffh,000h,0ffh,000h,0e0h,0eeh,0efh,0f0h,0f6h,0f8h,000h,000h,0ffh,0ffh,000h	; 8fa4  ................
	defb 0ffh,000h,0ffh,000h,0ffh,0ech,0edh,0ech,0edh,084h,000h,019h,0edh,0ech,0edh,0ech	; 8fb4  ................
	defb 0edh,0ech,0edh,0ech,0edh,0ech,0edh,0ech,0edh,0ech,0edh,0ech,0edh,0ech,0edh,0ech	; 8fc4  ................
	defb 0edh,0ech,0edh,0edh,0ech,0edh,098h,000h,005h,0edh,0ech,0edh,0ech,0ech,0edh,09ah	; 8fd4  ................
	defb 000h,004h,0edh,0ech,0edh,0edh,0ech,09bh,000h,003h,0edh,0ech,0ech,0edh,09bh,000h	; 8fe4  ................
	defb 003h,0ech,0edh,0edh,0ech,08bh,000h,003h,0eeh,000h,000h,0eeh,08bh,000h,003h,0edh	; 8ff4  ................
	defb 0ech,0e6h,0e5h,086h,000h,004h,0e9h,0f3h,0e8h,0f3h,0e7h,083h,000h,004h,0e9h,0f3h	; 9004  ................
	defb 0e8h,0f3h,0e7h,086h,000h,003h,0ech,0edh,0e4h,0e2h,086h,000h,004h,0edh,0ech,0edh	; 9014  ................
	defb 0ech,0edh,083h,000h,004h,0edh,0ech,0edh,0ech,0edh,086h,000h,003h,0edh,0ech,0e3h	; 9024  ................
	defb 0e1h,09bh,000h,005h,0ech,0edh,0f5h,0f4h,0f5h,0f4h,092h,000h,000h,0f1h,082h,0f2h	; 9034  ................
	defb 007h,0f0h,000h,000h,0edh,0ech,0f4h,0f5h,0f4h,095h,000h,000h,0e0h,083h,000h,003h	; 9044  ................
	defb 0e6h,0e5h,0edh,0ech,096h,000h,000h,0e0h,083h,000h,003h,0e4h,0e2h,0ech,0edh,086h	; 9054  ................
	defb 000h,004h,0e9h,0f3h,0e8h,0f3h,0e7h,083h,000h,007h,0e9h,0f3h,0e8h,0f3h,0e7h,000h	; 9064  ................
	defb 000h,0e0h,083h,000h,003h,0e3h,0e1h,0edh,0ech,086h,000h,004h,0edh,0ech,0edh,0ech	; 9074  ................
	defb 0edh,083h,000h,00fh,0ech,0edh,0ech,0edh,0ech,000h,000h,0e0h,000h,000h,0f5h,0f4h	; 9084  ................
	defb 0f5h,0f4h,0ech,0edh,089h,000h,001h,0fch,0f8h,083h,000h,001h,0fch,0f8h,084h,000h	; 9094  ................
	defb 000h,0e0h,082h,000h,004h,0f5h,0f4h,0f5h,0edh,0ech,089h,000h,001h,0f8h,0fch,083h	; 90a4  ................
	defb 000h,001h,0f8h,0fch,084h,000h,000h,0e0h,083h,000h,006h,0edh,0ech,0ech,0edh,000h	; 90b4  ................
	defb 000h,0f1h,082h,0f2h,000h,0f0h,082h,000h,001h,0fch,0f8h,083h,0efh,001h,0fch,0f8h	; 90c4  ................
	defb 084h,000h,000h,0e0h,083h,000h,003h,0e6h,0e5h,0edh,0ech,083h,000h,000h,0e0h,084h	; 90d4  ................
	defb 000h,007h,0f8h,0fch,0f6h,0eah,0f6h,0eah,0f8h,0fch,084h,000h,000h,0e0h,083h,000h	; 90e4  ................
	defb 003h,0e4h,0e2h,0ech,0edh,083h,000h,000h,0e0h,084h,000h,007h,0fch,0f8h,0f7h,0ebh	; 90f4  ................
	defb 0f7h,0ebh,0fch,0f8h,084h,000h,000h,0e0h,083h,000h,021h,0e3h,0e1h,0f5h,0f4h,0f5h	; 9104  ..........!.....
	defb 0f4h,0f5h,0f4h,0f5h,0f4h,0f5h,0f4h,0f5h,0f4h,0f5h,0f4h,0f5h,0f4h,0f5h,0f4h,0f5h	; 9114  ................
	defb 0f4h,0f5h,0f4h,0f5h,0f4h,0f5h,0f4h,0f5h,0f4h,0f5h,0f4h,0f5h,0f4h,087h,020h,001h	; 9124  .............. .
	defb 000h,07ch,082h,044h,006h,07ch,000h,0ffh,049h,07ch,000h,07ch,082h,044h,002h,07ch	; 9134  .|.D.|..I|.|.D.|
	defb 000h,03eh,082h,022h,006h,03eh,000h,0ffh,092h,03eh,000h,03eh,082h,022h,000h,03eh	; 9144  .>.".>...>.>.".>
	defb 083h,000h,003h,0f0h,008h,064h,052h,083h,000h,01bh,00fh,010h,026h,04ah,0fch,03ch	; 9154  .....dR.....&J.<
	defb 07eh,0e7h,0e7h,07eh,03ch,0fch,0ffh,000h,0ffh,021h,021h,0ffh,000h,0ffh,03fh,03ch	; 9164  ~..~<....!!...?<
	defb 07eh,0e7h,0e7h,07eh,03ch,03fh,083h,018h,085h,03ch,083h,07eh,002h,0ffh,0ffh,000h	; 9174  ~..~<?...<.~....
	defb 085h,0ffh,001h,000h,010h,085h,0efh,010h,010h,018h,03ch,07eh,018h,018h,07eh,03ch	; 9184  ..........<~..~<
	defb 018h,03ch,018h,0bdh,0a5h,0a5h,0bdh,018h,03ch,085h,0ffh,001h,098h,0f8h,085h,0ffh	; 9194  .<......<.......
	defb 001h,019h,01fh,085h,0ffh,00ah,099h,0ffh,0ffh,000h,0ffh,084h,084h,0ffh,000h,0ffh	; 91a4  ................
	defb 000h,085h,0ffh,001h,000h,010h,085h,0efh,000h,010h,083h,018h,085h,03ch,083h,07eh	; 91b4  .............<.~
	defb 002h,0ffh,0ffh,0efh,086h,010h,018h,0efh,010h,010h,019h,09dh,000h,0ffh,000h,01fh	; 91c4  ................
	defb 0f8h,0f0h,0fch,0f0h,0e0h,0f8h,000h,0f0h,003h,007h,01fh,00fh,007h,00fh,000h,0ffh	; 91d4  ................
	defb 086h,000h,017h,0ffh,000h,000h,080h,091h,0bbh,0ffh,000h,03fh,0e0h,0f0h,0f0h,0e0h	; 91e4  ...........?....
	defb 0e0h,0f8h,000h,0f0h,007h,00fh,00fh,007h,003h,007h,000h,087h,074h,000h,0f7h,084h	; 91f4  ............t...
	defb 017h,000h,0f7h,088h,017h,000h,0f7h,084h,017h,000h,0f7h,088h,017h,083h,0f7h,083h	; 9204  ................
	defb 017h,083h,0f7h,083h,017h,009h,070h,0a0h,0a0h,0a6h,0a6h,0a0h,0a0h,040h,070h,000h	; 9214  ......p......@p.
	defb 083h,0f0h,009h,000h,040h,070h,0a0h,0a0h,0a6h,0a6h,0a0h,0a0h,040h,08dh,0e0h,002h	; 9224  ....@p......@...
	defb 070h,070h,04fh,085h,074h,001h,040h,04fh,085h,074h,000h,040h,082h,0f0h,001h,0fbh	; 9234  ppO.t.@O.t.@....
	defb 0abh,082h,0a0h,007h,0d0h,080h,0d0h,0d8h,0d8h,0d0h,080h,0d0h,097h,070h,001h,040h	; 9244  .............p.@
	defb 000h,083h,0f0h,002h,000h,070h,047h,085h,0f4h,001h,040h,047h,085h,0f4h,000h,040h	; 9254  .....pG...@G...@
	defb 08dh,0e0h,002h,070h,070h,0a4h,085h,046h,009h,040h,0a4h,046h,046h,006h,006h,040h	; 9264  ...pp..F.@.FF..@
	defb 006h,040h,0a0h,085h,006h,001h,040h,0a0h,085h,006h,001h,040h,0abh,085h,076h,003h	; 9274  .@....@....@..v.
	defb 040h,0abh,076h,076h,083h,006h,001h,040h,0a0h,085h,006h,001h,040h,0a0h,085h,006h	; 9284  @.vv...@....@...
	defb 001h,040h	; 9294

; ----------------------------------------------------------------------
; DATOS escena_16: Sus opciones, su campo y sus caracteres, comprimidos
;   0x9296..0x9558  (706 bytes)
DATA_escena_16:
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9296  ................
	defb 0c2h,002h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,001h	; 92a6  ................
	defb 0e0h,003h,0a2h,002h,01fh,018h,08eh,000h,0c8h,000h,0ffh,000h,0ffh,0e4h,046h,000h	; 92b6  ..............F.
	defb 0c8h,0ffh,000h,0ffh,000h,0ech,0f6h,0f7h,0f8h,0fbh,0fch,00ch,000h,0ffh,0ffh,000h	; 92c6  ................
	defb 0ffh,000h,0ffh,000h,0ffh,08dh,000h,000h,0f6h,0dah,000h,002h,0f0h,0efh,0eeh,082h	; 92d6  ................
	defb 0edh,002h,0eeh,0efh,0f0h,095h,000h,000h,0f1h,088h,0f9h,000h,0ech,096h,000h,007h	; 92e6  ................
	defb 0f2h,0f3h,0f2h,0f3h,0f2h,0f3h,0f2h,0f3h,092h,000h,012h,0efh,0edh,0efh,000h,000h	; 92f6  ................
	defb 0f4h,0f3h,0f4h,0f3h,0f4h,0f3h,0f4h,0f3h,000h,0efh,0eeh,0edh,0eeh,0efh,08bh,000h	; 9306  ................
	defb 000h,0f1h,082h,0f9h,00ah,0ech,000h,0f4h,0f3h,0f4h,0f3h,0f4h,0f3h,0f4h,0f3h,0f1h	; 9316  ................
	defb 084h,0f9h,000h,0ech,08ch,000h,011h,0f2h,0f3h,000h,000h,0f4h,0f3h,0f4h,0f3h,0f4h	; 9326  ................
	defb 0f3h,0f4h,0f3h,000h,000h,0f2h,0f3h,0f2h,0f3h,089h,000h,01bh,0efh,0eeh,0efh,000h	; 9336  ................
	defb 0f4h,0f3h,000h,000h,0f4h,0f3h,0f4h,0f3h,0f4h,0f3h,0f4h,0f3h,000h,000h,0f4h,0f3h	; 9346  ................
	defb 0f4h,0f3h,000h,0f0h,0efh,0eeh,0efh,0f0h,082h,000h,000h,0f1h,082h,0f9h,013h,0ech	; 9356  ................
	defb 0f4h,0f3h,000h,000h,0f4h,0f3h,0f4h,0f3h,0f4h,0f3h,0f4h,0f3h,000h,000h,0f4h,0f3h	; 9366  ................
	defb 0f4h,0f3h,0f1h,084h,0f9h,000h,0ech,083h,000h,03bh,0f2h,0f3h,000h,0f4h,0f3h,000h	; 9376  .........;......
	defb 000h,0f4h,0f3h,0f4h,0f3h,0f4h,0f3h,0f4h,0f3h,000h,000h,0f4h,0f3h,0f4h,0f3h,000h	; 9386  ................
	defb 000h,0f2h,0f3h,0f2h,0f3h,000h,0f0h,0efh,0f0h,000h,0f4h,0f3h,000h,0f4h,0f3h,000h	; 9396  ................
	defb 000h,0f4h,0f3h,0f4h,0f3h,0f4h,0f3h,0f4h,0f3h,000h,000h,0f4h,0f3h,0f4h,0f3h,000h	; 93a6  ................
	defb 000h,0f4h,0f3h,0f4h,0f3h,000h,082h,0f9h,07fh,0ech,0f4h,0f3h,000h,0f4h,0f3h,000h	; 93b6  ................
	defb 000h,0f4h,0f3h,0f4h,0f3h,0f4h,0f3h,0f4h,0f3h,000h,000h,0f4h,0f3h,0f4h,0f3h,000h	; 93c6  ................
	defb 000h,0f4h,0f3h,0f4h,0f3h,000h,000h,0f2h,0f3h,000h,0f4h,0f3h,000h,0f4h,0f3h,000h	; 93d6  ................
	defb 000h,0f4h,0f3h,0f4h,0f3h,0f4h,0f3h,0f4h,0f3h,000h,000h,0f4h,0f3h,0f4h,0f3h,000h	; 93e6  ................
	defb 000h,0f4h,0f3h,0f4h,0f3h,000h,000h,0f4h,0f3h,000h,0f4h,0f3h,000h,0f4h,0f3h,000h	; 93f6  ................
	defb 000h,0f4h,0f3h,0f4h,0f3h,0f4h,0f3h,0f4h,0f3h,000h,000h,0f4h,0f3h,0f4h,0f3h,000h	; 9406  ................
	defb 000h,0f4h,0f3h,0f4h,0f3h,000h,000h,0f4h,0f3h,000h,0f4h,0f3h,000h,0f4h,0f3h,000h	; 9416  ................
	defb 000h,0f4h,0f3h,0f4h,0f3h,0f4h,0f3h,0f4h,0f3h,000h,000h,0f4h,0f3h,0f4h,0f3h,000h	; 9426  ................
	defb 000h,0f4h,0f3h,0f4h,0f3h,000h,000h,0f4h,0f3h,026h,000h,0f4h,0f3h,000h,0f4h,0f3h	; 9436  .........&......
	defb 000h,000h,0f4h,0f3h,0f4h,0f3h,0f4h,0f3h,0f4h,0f3h,000h,000h,0f4h,0f3h,0f4h,0f3h	; 9446  ................
	defb 000h,000h,0f4h,0f3h,0f4h,0f3h,000h,000h,0f4h,0f3h,000h,0f4h,0f3h,000h,0f4h,0f3h	; 9456  ................
	defb 0f5h,08eh,0fah,006h,0f5h,000h,0f4h,0f3h,0f4h,0f3h,000h,09fh,0f8h,004h,0f0h,0e0h	; 9466  ................
	defb 0e0h,0c0h,0c0h,082h,080h,083h,000h,083h,0ffh,084h,000h,082h,0ffh,085h,000h,001h	; 9476  ................
	defb 0ffh,0ffh,086h,000h,00ch,0ffh,00fh,007h,007h,003h,003h,001h,001h,000h,0e0h,0f8h	; 9486  ................
	defb 0feh,0feh,083h,0b4h,087h,080h,087h,0b4h,083h,000h,083h,0ffh,017h,018h,03ch,07eh	; 9496  ..............<~
	defb 018h,018h,07eh,03ch,018h,03ch,018h,0bdh,0a5h,0a5h,0bdh,018h,03ch,0aah,055h,0aah	; 94a6  ..~<.<......<.U.
	defb 055h,0aah,055h,0aah,055h,090h,0ffh,00ch,07eh,03ch,018h,018h,03ch,07eh,0ffh,07eh	; 94b6  U.U.U...~<..<~.~
	defb 07eh,03ch,018h,018h,03ch,083h,07eh,015h,03ch,0fbh,0d1h,080h,000h,000h,03eh,01fh	; 94c6  ~<..<.~.<.....>.
	defb 00fh,01fh,00fh,00fh,01fh,01fh,07ch,0fch,0f8h,0f0h,0f0h,0f8h,0fch,078h,082h,0f0h	; 94d6  ......|......x..
	defb 000h,010h,082h,0e0h,000h,010h,083h,000h,083h,0e0h,084h,000h,082h,0e0h,085h,000h	; 94e6  ................
	defb 001h,0e0h,0e0h,086h,000h,000h,0e0h,082h,0f0h,000h,010h,082h,0e0h,000h,000h,083h	; 94f6  ................
	defb 0e1h,083h,0feh,087h,010h,087h,0feh,083h,000h,003h,0f0h,0e0h,0e0h,010h,082h,0f0h	; 9506  ................
	defb 001h,0fbh,0abh,082h,0a0h,007h,0d0h,080h,0d0h,0d8h,0d8h,0d0h,080h,0d0h,087h,0efh	; 9516  ................
	defb 082h,0f0h,000h,010h,082h,0e0h,009h,010h,0f0h,0e0h,0e0h,010h,0f0h,0e0h,0e0h,010h	; 9526  ................
	defb 0e0h,082h,0e7h,082h,057h,001h,050h,0e0h,082h,0e7h,082h,057h,003h,050h,0e0h,0e7h	; 9536  ....W.P....W.P..
	defb 0e7h,084h,070h,082h,0e0h,001h,070h,070h,082h,050h,082h,0e0h,001h,070h,070h,082h	; 9546  ..p...pp.P...pp.
	defb 050h,000h	; 9556

; ----------------------------------------------------------------------
; DATOS escena_15: Sus opciones, su campo y sus caracteres, comprimidos
;   0x9558..0x976c  (532 bytes)
DATA_escena_15:
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9558  ................
	defb 014h,002h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,001h	; 9568  ................
	defb 070h,003h,0f4h,001h,022h,010h,05eh,000h,0c8h,000h,0ffh,000h,0ffh,0d4h,01eh,000h	; 9578  p...".^.........
	defb 0c8h,0ffh,000h,0ffh,000h,0f3h,0f4h,0f5h,0f6h,0f7h,0f8h,000h,0f5h,0f6h,0f7h,0f8h	; 9588  ................
	defb 000h,0f5h,0f6h,0f7h,0f8h,0fch,0ffh,0fdh,08bh,000h,000h,0f4h,08dh,000h,002h,0feh	; 9598  ................
	defb 0fch,0fbh,09dh,000h,001h,0feh,0ffh,09dh,000h,001h,0feh,0ffh,08ch,000h,003h,0fah	; 95a8  ................
	defb 0f8h,0f8h,0fbh,08ch,000h,001h,0fdh,0ffh,08ch,000h,003h,0fdh,0fch,0fch,0f8h,08ch	; 95b8  ................
	defb 000h,001h,0f8h,0fbh,082h,000h,005h,0f8h,0f8h,0fah,0fbh,0f8h,0ffh,083h,000h,003h	; 95c8  ................
	defb 0feh,0fch,0fch,0fdh,083h,000h,005h,0feh,0f8h,0fah,0feh,0f8h,0fbh,082h,000h,001h	; 95d8  ................
	defb 0feh,0ffh,082h,000h,000h,0feh,083h,0fch,000h,0fbh,083h,000h,003h,0feh,0fch,0fch	; 95e8  ................
	defb 0ffh,083h,000h,000h,0f9h,083h,0fch,000h,0f9h,082h,000h,001h,0fah,0ffh,082h,000h	; 95f8  ................
	defb 000h,0fah,083h,0fch,000h,0fdh,083h,000h,003h,0fah,0fch,0f5h,0f9h,083h,000h,000h	; 9608  ................
	defb 0fah,083h,0fch,000h,0fbh,082h,000h,001h,0feh,0fbh,082h,000h,005h,0f9h,0fdh,0feh	; 9618  ................
	defb 0ffh,0fdh,0f9h,083h,000h,003h,0fdh,0feh,0fdh,0ffh,083h,000h,005h,0fdh,0fdh,0fah	; 9628  ................
	defb 0fch,0fdh,0ffh,082h,000h,001h,0fah,0ffh,096h,000h,001h,0feh,0ffh,084h,000h,001h	; 9638  ................
	defb 0fdh,0ffh,09dh,000h,001h,0fah,0fbh,09dh,000h,001h,0feh,0ffh,09dh,000h,004h,0feh	; 9648  ................
	defb 0fch,0f8h,0f8h,0fbh,086h,000h,082h,0f8h,083h,000h,002h,0f8h,0f8h,0fbh,086h,000h	; 9658  ................
	defb 002h,0fah,0f8h,0f8h,082h,0fch,001h,0f4h,0ffh,086h,000h,002h,0feh,0fch,0ffh,083h	; 9668  ................
	defb 000h,002h,0fah,0fch,0ffh,086h,000h,001h,0feh,0f4h,084h,0fch,000h,0ffh,086h,000h	; 9678  ................
	defb 009h,0fah,0f5h,0fch,0f9h,000h,000h,0fah,0fch,0f5h,0fdh,086h,000h,000h,0f9h,086h	; 9688  ................
	defb 0fch,002h,0f8h,0f8h,0fbh,083h,000h,000h,0feh,082h,0fch,001h,0f8h,0f8h,082h,0fch	; 9698  ................
	defb 000h,0f8h,083h,000h,002h,0fah,0fbh,0f8h,089h,0fch,000h,0fbh,083h,000h,000h,0feh	; 96a8  ................
	defb 087h,0fch,000h,0ffh,083h,000h,000h,0feh,08bh,0fch,000h,0ffh,082h,000h,000h,0fah	; 96b8  ................
	defb 089h,0fch,000h,0fbh,082h,000h,000h,0f8h,08ch,0fch,082h,0f8h,08bh,0fch,082h,0f8h	; 96c8  ................
	defb 086h,0fch,086h,000h,04dh,0ffh,018h,03ch,07eh,018h,018h,07eh,03ch,018h,03ch,018h	; 96d8  ....M..<~..~<.<.
	defb 0bdh,0a5h,0a5h,0bdh,018h,03ch,0ffh,07eh,03ch,018h,018h,03ch,07eh,0ffh,0ffh,07eh	; 96e8  .....<.~<..<~..~
	defb 03ch,018h,018h,03ch,07eh,0ffh,020h,054h,0aah,055h,0aah,055h,0aah,055h,020h,054h	; 96f8  <..<~. T.U.U.U T
	defb 0aah,055h,08ah,004h,0ffh,0ffh,020h,014h,00ah,015h,00ah,005h,00ah,015h,020h,050h	; 9708  .U.... ....... P
	defb 0a8h,054h,0a8h,040h,0a0h,050h,0aah,055h,0aah,055h,0aah,055h,0aah,055h,0aah,055h	; 9718  .T.@.P.U.U.U.U.U
	defb 0aah,055h,022h,082h,0ffh,00fh,02ah,015h,00ah,005h,00ah,015h,00ah,005h,0aah,054h	; 9728  .U"...*........T
	defb 0a0h,040h,0a8h,054h,0a8h,040h,086h,000h,000h,040h,082h,0f0h,001h,0fbh,0abh,082h	; 9738  .@.T.@...@......
	defb 0a0h,008h,0d0h,080h,0d0h,0d8h,0d8h,0d0h,080h,0d0h,070h,082h,075h,082h,045h,001h	; 9748  ..........p.u.E.
	defb 040h,0e0h,082h,0e7h,082h,057h,000h,050h,08dh,060h,001h,001h,001h,09ch,060h,082h	; 9758  @....W.P.`....`.
	defb 001h,08fh,060h,000h	; 9768

; ----------------------------------------------------------------------
; DATOS escena_14: Sus opciones, su campo y sus caracteres, comprimidos
;   0x976c..0x997e  (530 bytes)
DATA_escena_14:
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 976c  ................
	defb 012h,002h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,001h	; 977c  ................
	defb 0d0h,003h,0f2h,001h,01fh,010h,04eh,000h,0c8h,000h,0ffh,000h,0ffh,0f0h,03eh,000h	; 978c  ......N.......>.
	defb 0c8h,0ffh,000h,0ffh,000h,0edh,0f3h,0f4h,0f5h,0fbh,0fch,005h,000h,0ffh,0ffh,000h	; 979c  ................
	defb 0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0c9h,000h,083h,0f7h,09bh,000h,083h,0f1h,095h	; 97ac  ................
	defb 000h,083h,0f7h,001h,000h,000h,083h,0f1h,085h,000h,084h,0f5h,000h,0edh,089h,000h	; 97bc  ................
	defb 082h,0f1h,083h,0f8h,082h,0f1h,085h,000h,084h,0eeh,001h,0edh,000h,084h,0fch,083h	; 97cc  ................
	defb 000h,082h,0f1h,083h,0f0h,082h,0f1h,085h,000h,084h,0eeh,001h,0edh,000h,084h,0fch	; 97dc  ................
	defb 082h,0f5h,000h,000h,082h,0f1h,083h,0f0h,082h,0f1h,085h,000h,084h,0eeh,001h,0edh	; 97ec  ................
	defb 000h,084h,0fch,083h,0f5h,082h,0f1h,083h,0f0h,082h,0f1h,085h,000h,084h,0eeh,001h	; 97fc  ................
	defb 0edh,000h,084h,0fch,084h,0f5h,001h,0f1h,0f1h,083h,0f0h,082h,0f1h,085h,0fch,084h	; 980c  ................
	defb 0eeh,001h,0edh,000h,084h,0fch,084h,0eeh,001h,0f1h,0f1h,083h,0f0h,082h,0f1h,085h	; 981c  ................
	defb 0fch,082h,0eeh,083h,0f8h,084h,0fch,084h,0eeh,001h,0f1h,0f1h,083h,0f0h,082h,0f1h	; 982c  ................
	defb 085h,0fch,082h,0eeh,083h,0f0h,084h,0fch,084h,0eeh,001h,0f1h,0f1h,083h,0f0h,082h	; 983c  ................
	defb 0f1h,085h,0fch,082h,0eeh,083h,0f0h,084h,0fch,084h,0eeh,001h,0f1h,0f1h,083h,0f0h	; 984c  ................
	defb 082h,0f1h,085h,0fch,082h,0eeh,083h,0f0h,084h,0fch,084h,0eeh,001h,0f1h,0f1h,083h	; 985c  ................
	defb 0f0h,082h,0f1h,085h,0fch,082h,0eeh,083h,0f0h,084h,0fch,09fh,0fah,087h,080h,07fh	; 986c  ................
	defb 000h,0ffh,0ffh,008h,091h,085h,089h,081h,0ffh,0c3h,0c3h,0cbh,0d3h,0c3h,0cbh,0d3h	; 987c  ................
	defb 0dbh,0c3h,0cbh,0d3h,0c3h,0cbh,0d3h,0c3h,000h,000h,091h,0a5h,089h,081h,081h,000h	; 988c  ................
	defb 0ffh,081h,091h,0a5h,089h,081h,081h,0ffh,018h,03ch,07eh,018h,018h,07eh,03ch,018h	; 989c  .........<~..~<.
	defb 03ch,018h,0bdh,0a5h,0a5h,0bdh,018h,03ch,000h,000h,0ffh,008h,091h,085h,089h,081h	; 98ac  <......<........
	defb 000h,0c3h,0c3h,0cbh,0d3h,0c3h,0cbh,0d3h,0ffh,000h,091h,0a5h,089h,081h,081h,000h	; 98bc  ................
	defb 0ffh,0c3h,0cbh,0d3h,0c3h,0cbh,0d3h,0c3h,000h,081h,091h,0a5h,089h,081h,081h,0ffh	; 98cc  ................
	defb 0aah,055h,0aah,055h,0aah,055h,0aah,055h,0ffh,07eh,03ch,018h,018h,03ch,07eh,0ffh	; 98dc  .U.U.U.U.~<..<~.
	defb 0ffh,081h,091h,0a5h,089h,081h,081h,0ffh,0ffh,081h,091h,0a5h,08dh,0ffh,0ffh,000h	; 98ec  ................
	defb 00fh,01fh,0e0h,0d0h,0e4h,0e8h,0e0h,0f0h,007h,0f8h,007h,01fh,027h,00bh,007h,00fh	; 98fc  ............'...
	defb 0f0h,087h,010h,002h,009h,069h,069h,084h,0f1h,001h,0efh,0e1h,085h,0e7h,087h,0f1h	; 990c  .....ii.........
	defb 001h,0e1h,0e1h,083h,01eh,003h,01fh,0e1h,0e0h,0e1h,083h,0e7h,001h,0efh,0e0h,082h	; 991c  ................
	defb 0f0h,001h,0fbh,0abh,082h,0a0h,00ah,0d0h,080h,0d0h,0d8h,0d8h,0d0h,080h,0d0h,009h	; 992c  ................
	defb 069h,069h,084h,0f1h,001h,0efh,0e1h,085h,0e7h,001h,0e1h,0e1h,083h,01eh,001h,01fh	; 993c  ii..............
	defb 0e1h,087h,0f1h,001h,0efh,0e1h,083h,0e7h,001h,0efh,0e0h,087h,0e1h,000h,0e0h,082h	; 994c  ................
	defb 0e7h,082h,057h,002h,050h,0e0h,0e1h,083h,0e7h,00bh,0efh,0e0h,0e0h,0e1h,0e7h,0e7h	; 995c  ..W.P...........
	defb 007h,007h,00fh,0e0h,0e0h,001h,083h,007h,003h,00fh,0e0h,0e0h,001h,083h,007h,002h	; 996c  ................
	defb 00fh,0e0h	; 997c

; ----------------------------------------------------------------------
; DATOS escena_13: Sus opciones, su campo y sus caracteres, comprimidos
;   0x997e..0x9c31  (691 bytes)
DATA_escena_13:
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 997e  ................
	defb 0b3h,002h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,001h	; 998e  ................
	defb 0e0h,003h,093h,002h,01eh,010h,016h,000h,0c8h,000h,0ffh,000h,0ffh,0b4h,03eh,000h	; 999e  ..............>.
	defb 0c8h,0ffh,000h,0ffh,000h,0ech,0f6h,0f7h,0f8h,0fbh,0fch,002h,0f7h,0f8h,0fbh,0fch	; 99ae  ................
	defb 002h,000h,0ffh,0ffh,08bh,000h,000h,0f6h,0afh,000h,006h,0f1h,0f9h,0f9h,0f8h,0f8h	; 99be  ................
	defb 0f9h,0f0h,099h,000h,005h,0f2h,0f2h,0eeh,0eeh,0f2h,0efh,096h,000h,009h,0f1h,0f9h	; 99ce  ................
	defb 0f9h,0f5h,0f4h,0fah,0f4h,0fah,0f9h,0f0h,096h,000h,008h,0f2h,0f2h,0f5h,0f4h,0f3h	; 99de  ................
	defb 0f4h,0f3h,0f2h,0efh,093h,000h,000h,0f1h,083h,0f9h,007h,0f5h,0f4h,0fah,0f4h,0fah	; 99ee  ................
	defb 0f9h,0f9h,0f0h,093h,000h,083h,0f2h,007h,0f5h,0f4h,0f3h,0f4h,0f3h,0f2h,0f2h,0efh	; 99fe  ................
	defb 090h,000h,000h,0f1h,085h,0f9h,008h,0f5h,0f4h,0fah,0f9h,0f5h,0f4h,0fah,0f9h,0f0h	; 9a0e  ................
	defb 090h,000h,085h,0f2h,008h,0f5h,0f4h,0f3h,0f2h,0f5h,0f4h,0f3h,0f2h,0efh,08dh,000h	; 9a1e  ................
	defb 000h,0f1h,083h,0f9h,002h,0f5h,0f4h,0fah,084h,0f9h,005h,0f5h,0f4h,0fah,0f9h,0f9h	; 9a2e  ................
	defb 0f0h,08dh,000h,083h,0f2h,002h,0f5h,0f4h,0f3h,084h,0f2h,005h,0f5h,0f4h,0f3h,0f2h	; 9a3e  ................
	defb 0f2h,0efh,08ah,000h,000h,0f1h,085h,0f9h,002h,0f5h,0f4h,0fah,086h,0f9h,004h,0f5h	; 9a4e  ................
	defb 0f4h,0fah,0f9h,0f0h,08ah,000h,085h,0f2h,002h,0f5h,0f4h,0f3h,086h,0f2h,004h,0f5h	; 9a5e  ................
	defb 0f4h,0f3h,0f2h,0efh,087h,000h,000h,0f1h,083h,0f9h,002h,0f5h,0f4h,0fah,084h,0f9h	; 9a6e  ................
	defb 002h,0f5h,0f4h,0fah,082h,0f9h,005h,0f5h,0f4h,0fah,0f9h,0f9h,0f0h,087h,000h,083h	; 9a7e  ................
	defb 0f2h,002h,0f5h,0f4h,0f3h,084h,0f2h,002h,0f5h,0f4h,0f3h,082h,0f2h,005h,0f5h,0f4h	; 9a8e  ................
	defb 0f3h,0f2h,0f2h,0efh,084h,000h,000h,0f1h,085h,0f9h,002h,0f5h,0f4h,0fah,084h,0f9h	; 9a9e  ................
	defb 002h,0f5h,0f4h,0fah,084h,0f9h,004h,0f5h,0f4h,0fah,0f9h,0f0h,084h,000h,085h,0f2h	; 9aae  ................
	defb 002h,0f5h,0f4h,0f3h,084h,0f2h,002h,0f5h,0f4h,0f3h,084h,0f2h,007h,0f5h,0f4h,0f3h	; 9abe  ................
	defb 0f2h,0efh,000h,000h,0f1h,083h,0f9h,002h,0f5h,0f4h,0fah,084h,0f9h,002h,0f5h,0f4h	; 9ace  ................
	defb 0fah,088h,0f9h,007h,0f5h,0f4h,0fah,0f9h,0f9h,0f0h,000h,000h,083h,0f2h,002h,0f5h	; 9ade  ................
	defb 0f4h,0f3h,084h,0f2h,002h,0f5h,0f4h,0f3h,083h,0f2h,023h,0fbh,0ech,0fbh,0ech,0fbh	; 9aee  ..........#.....
	defb 0ech,0fbh,0ech,0fbh,0ech,0fbh,0ech,0fbh,0ech,0fbh,0ech,0fbh,0ech,0fbh,0ech,0fbh	; 9afe  ................
	defb 0ech,0fbh,0ech,0fbh,0ech,0fbh,0ech,0fbh,0ech,0fbh,0ech,055h,0aah,055h,055h,083h	; 9b0e  ...........U.UU.
	defb 0aah,006h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,083h,000h,004h,0ffh,0ffh,000h,0ffh	; 9b1e  ................
	defb 000h,084h,080h,042h,07fh,080h,07fh,0c0h,0e0h,0c0h,080h,080h,07fh,080h,07fh,003h	; 9b2e  ...B............
	defb 007h,003h,001h,000h,0ffh,000h,0ffh,0fdh,0ffh,0dfh,0dfh,0ffh,0fdh,0fdh,0ffh,00dh	; 9b3e  ................
	defb 000h,007h,007h,000h,001h,001h,000h,0fbh,003h,0fbh,003h,0fbh,003h,0fbh,003h,0cfh	; 9b4e  ................
	defb 0c0h,0cfh,0c0h,0cfh,0c0h,0cfh,0c0h,018h,03ch,07eh,018h,018h,07eh,03ch,018h,03ch	; 9b5e  ........<~..~<.<
	defb 018h,0bdh,0a5h,0a5h,0bdh,018h,03ch,084h,0ffh,002h,000h,0ffh,000h,084h,0ffh,00eh	; 9b6e  ......<.........
	defb 0dfh,0ffh,0fdh,0ffh,07fh,07fh,0ffh,0ffh,01fh,0ffh,00dh,055h,0aah,055h,055h,083h	; 9b7e  ...........U.UU.
	defb 0aah,005h,07eh,07eh,03ch,018h,018h,03ch,083h,07eh,015h,03ch,0fbh,0d1h,080h,000h	; 9b8e  ..~~<..<.~.<....
	defb 000h,03eh,01fh,00fh,01fh,00fh,00fh,01fh,01fh,07ch,0fch,0f8h,0f0h,0f0h,0f8h,0fch	; 9b9e  .>.......|......
	defb 078h,082h,0bah,004h,0abh,0abh,0bah,0abh,0bah,08ah,0b1h,004h,010h,010h,0a1h,010h	; 9bae  x...............
	defb 0a1h,084h,010h,002h,001h,010h,001h,082h,0b0h,004h,010h,010h,001h,010h,001h,082h	; 9bbe  ................
	defb 0b0h,013h,010h,010h,001h,010h,001h,0a1h,010h,0a1h,0a1h,010h,0a1h,0a1h,010h,0a1h	; 9bce  ................
	defb 0b1h,0a1h,0a1h,0b1h,0a1h,0a1h,090h,0b1h,082h,0f0h,001h,0fbh,0abh,082h,0a0h,007h	; 9bde  ................
	defb 0d0h,080h,0d0h,0d8h,0d8h,0d0h,080h,0d0h,082h,0b0h,004h,010h,010h,0a1h,010h,0a1h	; 9bee  ................
	defb 082h,0b0h,00ch,010h,010h,0a1h,010h,0a1h,0b0h,0b1h,0b1h,010h,010h,0a1h,010h,0a1h	; 9bfe  ................
	defb 082h,0bah,005h,0abh,0abh,0bah,0abh,0bah,0e0h,082h,0e7h,082h,057h,003h,050h,0e0h	; 9c0e  ............W.P.
	defb 0e7h,0e7h,084h,070h,082h,0e0h,001h,070h,070h,082h,050h,082h,0e0h,001h,070h,070h	; 9c1e  ...p...pp.P...pp
	defb 082h,050h,000h	; 9c2e

; ----------------------------------------------------------------------
; DATOS escena_12: Sus opciones, su campo y sus caracteres, comprimidos
;   0x9c31..0x9efe  (717 bytes)
DATA_escena_12:
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; 9c31  ................
	defb 0cdh,002h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,001h	; 9c41  ................
	defb 0c0h,004h,0adh,002h,030h,010h,036h,000h,0c8h,000h,0ffh,000h,0ffh,0f0h,076h,000h	; 9c51  ....0.6.......v.
	defb 0c8h,0ffh,000h,0ffh,000h,0deh,0eeh,0efh,0f0h,0f3h,0fch,000h,0efh,0f0h,0f3h,0fch	; 9c61  ................
	defb 000h,0efh,0f0h,0f3h,0fch,0edh,0ech,0edh,0edh,0ech,0e4h,0ech,000h,000h,0edh,0ech	; 9c71  ................
	defb 0edh,000h,000h,0ech,0e6h,0e7h,085h,0ech,083h,000h,003h,0ech,0edh,0edh,0ech,085h	; 9c81  ................
	defb 000h,000h,0e4h,088h,000h,001h,0dfh,0ebh,08dh,000h,000h,0e1h,084h,000h,000h,0e3h	; 9c91  ................
	defb 088h,000h,000h,0e3h,084h,000h,001h,0deh,0eah,087h,000h,000h,0e2h,094h,000h,002h	; 9ca1  ................
	defb 0e0h,0ebh,0e1h,083h,000h,003h,0deh,0f0h,0f1h,0f2h,091h,000h,002h,0dfh,0f1h,0f0h	; 9cb1  ................
	defb 082h,0f2h,007h,0f1h,0ebh,000h,000h,0e3h,0edh,0ech,0edh,086h,000h,001h,0e0h,0ebh	; 9cc1  ................
	defb 089h,000h,005h,0edh,0ech,000h,0e4h,0edh,0ech,087h,000h,001h,0e0h,0e5h,082h,000h	; 9cd1  ................
	defb 006h,0dfh,0f2h,0f2h,0f0h,0f1h,0f0h,0eah,092h,000h,003h,0ebh,0e6h,0e7h,0e1h,082h	; 9ce1  ................
	defb 000h,004h,0dfh,0ebh,0e3h,0ech,0e4h,093h,000h,000h,0f1h,082h,0f2h,000h,0ebh,093h	; 9cf1  ................
	defb 000h,002h,0dfh,0f1h,0e5h,083h,000h,003h,0eah,0ech,0e6h,0e7h,08bh,000h,000h,0e1h	; 9d01  ................
	defb 085h,000h,005h,0e6h,0f0h,0f0h,0f2h,0f2h,0e7h,084h,000h,001h,0dfh,0eah,088h,000h	; 9d11  ................
	defb 003h,0e0h,0eah,000h,0e2h,086h,000h,004h,0edh,0edh,0e2h,0edh,0edh,08fh,000h,005h	; 9d21  ................
	defb 0e8h,0f1h,0f0h,0f2h,0f0h,0e7h,086h,000h,000h,0e2h,088h,000h,001h,0e6h,0e7h,086h	; 9d31  ................
	defb 000h,005h,0edh,0edh,0dfh,0ebh,0ech,0e3h,086h,000h,000h,0e4h,086h,000h,006h,0e6h	; 9d41  ................
	defb 0f1h,0f2h,0f2h,0f0h,0f1h,0e5h,085h,000h,001h,0e6h,0eah,090h,000h,005h,0dfh,0e5h	; 9d51  ................
	defb 0ech,0edh,0e3h,0e4h,09ah,000h,000h,0e4h,08dh,000h,001h,0f3h,0f4h,08ah,000h,000h	; 9d61  ................
	defb 0f3h,08dh,000h,005h,0f9h,0f4h,000h,0efh,0f7h,0f5h,085h,000h,005h,0f7h,0f9h,0fah	; 9d71  ................
	defb 0f9h,0fah,0fbh,08ch,000h,006h,0f3h,0fbh,0f6h,0eeh,000h,0f8h,0f6h,084h,000h,000h	; 9d81  ................
	defb 0f3h,085h,0fbh,083h,000h,008h,0f3h,0f9h,0f9h,0fah,0f4h,000h,000h,0f3h,0f9h,082h	; 9d91  ................
	defb 0fbh,004h,0f9h,0f4h,0f7h,0fbh,0f4h,082h,000h,000h,0f3h,086h,0fbh,003h,0f9h,0fah	; 9da1  ................
	defb 0f9h,0fah,084h,0fbh,001h,0f9h,0fah,089h,0fbh,002h,0f9h,0fah,0fah,087h,0fbh,017h	; 9db1  ................
	defb 001h,002h,005h,00ah,005h,002h,005h,00ah,005h,00ah,005h,002h,001h,002h,005h,002h	; 9dc1  ................
	defb 001h,002h,005h,002h,001h,022h,015h,0aah,082h,000h,011h,008h,010h,008h,014h,028h	; 9dd1  .....".........(
	defb 014h,028h,014h,008h,014h,028h,055h,0aah,014h,028h,010h,008h,004h,082h,000h,042h	; 9de1  .(...(U..(.....B
	defb 055h,0aah,014h,02ah,014h,008h,014h,028h,040h,0a0h,040h,080h,040h,0a2h,055h,0aah	; 9df1  U..*...(@.@.@.U.
	defb 015h,02ah,055h,02ah,005h,02ah,055h,00ah,050h,0aah,054h,0a0h,050h,0a8h,054h,0aah	; 9e01  .*U*.*U.P.T.P.T.
	defb 015h,02ah,055h,02ah,055h,02ah,015h,00ah,015h,02ah,055h,02ah,015h,02ah,055h,02ah	; 9e11  .*U*U*...*U*.*U*
	defb 040h,0a0h,050h,0a8h,050h,0a0h,050h,080h,050h,0a0h,040h,080h,040h,0a0h,050h,080h	; 9e21  @.P.P.P.P.@.@.P.
	defb 055h,0a8h,040h,084h,000h,003h,055h,0aah,045h,002h,083h,000h,075h,018h,03ch,07eh	; 9e31  U.@...U.E...u.<~
	defb 018h,018h,07eh,03ch,018h,03ch,018h,0bdh,0a5h,0a5h,0bdh,018h,03ch,014h,02ah,055h	; 9e41  ..~<.<......<.*U
	defb 0aah,055h,0aah,055h,0aah,044h,0aah,055h,0aah,055h,0aah,055h,0aah,055h,0aah,055h	; 9e51  .U.U.D.U.U.U.U.U
	defb 0aah,055h,0aah,055h,0aah,002h,005h,002h,005h,022h,055h,0aah,055h,080h,040h,0a8h	; 9e61  .U.U....."U.U.@.
	defb 054h,0a8h,054h,0aah,055h,0aah,055h,0a8h,054h,0a8h,054h,0aah,050h,0a8h,054h,0a8h	; 9e71  T.T.U.U.T.T.P.T.
	defb 050h,0aah,055h,0a8h,050h,02ah,015h,00ah,015h,00ah,055h,02ah,055h,02ah,055h,02ah	; 9e81  P.U.P*....U*U*U*
	defb 055h,0aah,055h,02ah,015h,022h,054h,02ah,055h,0aah,055h,0aah,055h,008h,054h,028h	; 9e91  U.U*."T*U.U.U.T(
	defb 055h,0aah,055h,0aah,055h,0aah,055h,0aah,055h,0aah,055h,0aah,055h,07eh,07eh,03ch	; 9ea1  U.U.U.U.U.U.U~~<
	defb 018h,018h,03ch,083h,07eh,015h,03ch,0fbh,0d1h,080h,000h,000h,03eh,01fh,00fh,01fh	; 9eb1  ..<.~.<.....>...
	defb 00fh,00fh,01fh,01fh,07ch,0fch,0f8h,0f0h,0f0h,0f8h,0fch,078h,0ffh,0d0h,082h,0f0h	; 9ec1  ....|......x....
	defb 001h,0fbh,0abh,082h,0a0h,006h,0d0h,080h,0d0h,0d8h,0d8h,0d0h,080h,098h,0d0h,0c7h	; 9ed1  ................
	defb 040h,000h,0e0h,082h,0e7h,082h,057h,003h,050h,0e0h,0e7h,0e7h,084h,070h,082h,0e0h	; 9ee1  @.....W.P....p..
	defb 001h,070h,070h,082h,050h,082h,0e0h,001h,070h,070h,082h,050h,000h	; 9ef1  .pp.P...pp.P.

; ----------------------------------------------------------------------
; DATOS escena_11: Sus opciones, su campo y sus caracteres, comprimidos
;   0x9efe..0xa1e6  (744 bytes)
DATA_escena_11:
	defb 000h,0ffh,090h,0ffh,002h,0ffh,0ech,0ffh,010h,0ffh,040h,0ffh,018h,0ffh,000h,0ffh	; 9efe  ..........@.....
	defb 0e8h,002h,0ffh,01bh,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,0fah,0ffh,000h,001h	; 9f0e  ................
	defb 090h,004h,0c8h,002h,01fh,02ch,086h,000h,0c8h,000h,0ffh,000h,0ffh,0f0h,046h,000h	; 9f1e  .....,........F.
	defb 0c8h,0ffh,000h,0ffh,000h,0e1h,0f0h,0f1h,0f2h,0fbh,0fch,005h,000h,0ffh,0ffh,000h	; 9f2e  ................
	defb 0ffh,0e0h,0ffh,0cbh,0ffh,0ffh,000h,0d4h,000h,005h,0fah,0f9h,0f8h,0f7h,0f6h,0f5h	; 9f3e  ................
	defb 099h,000h,005h,0efh,0eeh,0edh,0ech,0ebh,0eah,088h,000h,004h,0fah,0f8h,0f7h,0f6h	; 9f4e  ................
	defb 0f5h,086h,000h,000h,0f0h,083h,000h,005h,0efh,0eeh,0edh,0ech,0ebh,0eah,088h,000h	; 9f5e  ................
	defb 004h,0efh,0edh,0ech,0ebh,0eah,08bh,000h,005h,0efh,0eeh,0edh,0ech,0ebh,0eah,088h	; 9f6e  ................
	defb 000h,004h,0efh,0edh,0ech,0ebh,0eah,08bh,000h,009h,0efh,0eeh,0edh,0ech,0ebh,0eah	; 9f7e  ................
	defb 000h,0f9h,0f8h,0f6h,084h,000h,004h,0efh,0edh,0ech,0ebh,0eah,08bh,000h,009h,0efh	; 9f8e  ................
	defb 0eeh,0edh,0ech,0ebh,0eah,000h,0eeh,0edh,0ebh,084h,000h,004h,0efh,0edh,0ech,0ebh	; 9f9e  ................
	defb 0eah,08bh,000h,009h,0efh,0eeh,0edh,0ech,0ebh,0eah,000h,0eeh,0edh,0ebh,084h,000h	; 9fae  ................
	defb 004h,0efh,0edh,0ech,0ebh,0eah,08bh,000h,009h,0efh,0eeh,0edh,0ech,0ebh,0eah,000h	; 9fbe  ................
	defb 0eeh,0edh,0ebh,084h,000h,004h,0efh,0edh,0ech,0ebh,0eah,08bh,000h,009h,0efh,0eeh	; 9fce  ................
	defb 0edh,0ech,0ebh,0eah,0f6h,0eeh,0edh,0ebh,083h,000h,000h,0e1h,084h,0e9h,000h,0e2h	; 9fde  ................
	defb 083h,000h,000h,0f1h,082h,000h,002h,0f1h,000h,0e3h,089h,0e8h,003h,0e4h,000h,000h	; 9fee  ................
	defb 0e3h,086h,0e8h,000h,0e4h,087h,000h,000h,0e1h,08bh,0e9h,001h,000h,0e5h,088h,0e7h	; 9ffe  ................
	defb 000h,0e6h,085h,000h,000h,0e3h,08ch,0e8h,000h,0f4h,08ah,0f3h,005h,0f4h,0f4h,0f2h	; a00e  ................
	defb 000h,000h,0e5h,08dh,0e7h,08eh,0f3h,001h,0f4h,0f4h,08eh,0f3h,059h,001h,0feh,0f8h	; a01e  ............Y...
	defb 01fh,0c0h,03fh,080h,0ffh,080h,03fh,01fh,0f0h,003h,0feh,001h,0ffh,003h,0f8h,007h	; a02e  ..?...?.........
	defb 00fh,0c0h,07fh,07fh,0ffh,080h,03fh,0e0h,0e0h,00fh,0fch,0feh,0ffh,001h,0fch,007h	; a03e  ......?.........
	defb 0e0h,0c0h,07fh,07fh,000h,080h,01fh,0f0h,00fh,003h,0fch,0feh,000h,0ffh,022h,0ffh	; a04e  ..............".
	defb 000h,000h,0ddh,0ffh,000h,0ffh,022h,0ffh,077h,000h,0ddh,0ffh,077h,0ffh,022h,000h	; a05e  ......".w...w.".
	defb 077h,000h,0ffh,000h,0ffh,077h,0ddh,088h,022h,088h,022h,088h,022h,077h,055h,088h	; a06e  w....w.."."."wU.
	defb 0aah,088h,0aah,088h,0aah,055h,055h,085h,0aah,052h,011h,055h,0eeh,0aah,0eeh,0aah	; a07e  .....UU..R.U....
	defb 0eeh,0aah,011h,054h,0eeh,0abh,0eeh,0abh,0eeh,0abh,011h,044h,0eeh,0bbh,0eeh,0bbh	; a08e  ...T.......D....
	defb 0eeh,0bbh,018h,03ch,07eh,018h,018h,07eh,03ch,018h,03ch,018h,0bdh,0a5h,0a5h,0bdh	; a09e  ...<~..~<.<.....
	defb 018h,03ch,080h,03fh,00fh,0f8h,003h,0fch,001h,0ffh,0ffh,000h,000h,0ffh,000h,0ffh	; a0ae  .<.?............
	defb 000h,0ffh,0aah,000h,000h,0ffh,000h,0ffh,000h,0ffh,097h,003h,0feh,0feh,088h,022h	; a0be  ..............."
	defb 088h,022h,0d3h,081h,088h,0aah,088h,0aah,088h,0aah,0efh,043h,0feh,084h,0aah,025h	; a0ce  .".........C...%
	defb 0cfh,086h,0eeh,0aah,0eeh,0aah,0eeh,0aah,0b9h,0efh,0eeh,0abh,0eeh,0abh,0eeh,0abh	; a0de  ................
	defb 0f3h,0e1h,0c0h,07fh,07fh,0bbh,0eeh,0bbh,0ffh,07eh,03ch,018h,018h,03ch,07eh,0ffh	; a0ee  .........~<..<~.
	defb 07eh,07eh,03ch,018h,018h,03ch,083h,07eh,02ah,03ch,0fbh,0d1h,080h,000h,000h,03eh	; a0fe  ~~<..<.~*<.....>
	defb 01fh,00fh,01fh,00fh,00fh,01fh,01fh,07ch,0fch,0f8h,0f0h,0f0h,0f8h,0fch,078h,0a0h	; a10e  .......|......x.
	defb 00bh,00ah,0b0h,00ah,0b0h,00ah,0bah,0a0h,00bh,00ah,0b0h,00ah,0b0h,00ah,0bah,0a0h	; a11e  ................
	defb 00bh,0b0h,0b0h,00ah,082h,0b0h,019h,0a0h,00bh,0b0h,0b0h,00ah,0b0h,0b0h,0bah,0a0h	; a12e  ................
	defb 00bh,0b0h,00ah,00ah,0b0h,0b0h,0bah,0a0h,00bh,0b0h,00ah,00ah,0b0h,0b0h,0bah,0abh	; a13e  ................
	defb 0abh,085h,0bah,001h,0abh,0abh,085h,0bah,001h,0abh,0abh,085h,0bah,001h,0abh,0abh	; a14e  ................
	defb 085h,0bah,001h,0abh,0abh,085h,0bah,001h,0abh,0abh,085h,0bah,001h,0abh,0abh,085h	; a15e  ................
	defb 0bah,001h,0abh,0abh,085h,0bah,001h,0abh,0abh,085h,0bah,082h,0f0h,001h,0fbh,0abh	; a16e  ................
	defb 082h,0a0h,023h,0d0h,080h,0d0h,0d8h,0d8h,0d0h,080h,0d0h,0a0h,00bh,00ah,0b0h,00ah	; a17e  ..#.............
	defb 0b0h,00ah,0bah,0a0h,00bh,00ah,0b0h,00ah,0b0h,00ah,0bah,0a0h,00bh,00ah,0b0h,00ah	; a18e  ................
	defb 0b0h,00ah,0bah,00bh,00ah,0a0h,0a0h,083h,0bah,001h,00bh,00ah,085h,0bah,002h,00ah	; a19e  ................
	defb 00ah,0a0h,084h,0bah,001h,00bh,00bh,085h,0bah,001h,00bh,0b0h,085h,0bah,082h,00bh	; a1ae  ................
	defb 001h,0b0h,0b0h,082h,0bah,000h,0e0h,082h,0e7h,082h,057h,001h,050h,0e0h,082h,0e7h	; a1be  ..........W.P...
	defb 082h,057h,003h,050h,0e0h,0e7h,0e7h,084h,070h,082h,0e0h,001h,070h,070h,082h,050h	; a1ce  .W.P....p...pp.P
	defb 082h,0e0h,001h,070h,070h,082h,050h,000h	; a1de  ...pp.P.

; ----------------------------------------------------------------------
; DATOS escena_10: Sus opciones, su campo y sus caracteres, comprimidos
;   0xa1e6..0xa4a4  (702 bytes)
DATA_escena_10:
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a1e6  ................
	defb 0beh,002h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,001h	; a1f6  ................
	defb 020h,004h,09eh,002h,01fh,048h,02eh,000h,0c8h,000h,0ffh,000h,0ffh,0cch,056h,000h	; a206   ....H........V.
	defb 0c8h,0ffh,000h,0ffh,000h,0e8h,0f3h,0f4h,0f5h,0f9h,0fch,00ch,000h,0ffh,0ffh,000h	; a216  ................
	defb 0ffh,000h,0ffh,000h,0ffh,08eh,000h,000h,0f3h,0beh,000h,000h,0f4h,0ffh,000h,095h	; a226  ................
	defb 000h,005h,0f8h,0f7h,0f8h,0f7h,0f8h,0f7h,085h,000h,005h,0f8h,0f7h,0f8h,0f7h,0f8h	; a236  ................
	defb 0f7h,08dh,000h,084h,0f2h,000h,0f7h,085h,000h,084h,0f2h,000h,0f7h,08dh,000h,084h	; a246  ................
	defb 0f2h,000h,0f7h,085h,000h,005h,0f2h,0f1h,0f2h,0f1h,0f2h,0f7h,08dh,000h,084h,0f2h	; a256  ................
	defb 000h,0f7h,085h,000h,084h,0f2h,000h,0f7h,08dh,000h,00bh,0f2h,0f1h,0f2h,0f1h,0f2h	; a266  ................
	defb 0f7h,0f8h,0f7h,0f8h,0f7h,0f8h,0f7h,084h,0f2h,000h,0f7h,087h,000h,005h,0f8h,0f7h	; a276  ................
	defb 0f8h,0f7h,0f8h,0f7h,084h,0f2h,000h,0f0h,084h,0f2h,00ah,0eah,0f2h,0f2h,0f1h,0f2h	; a286  ................
	defb 0f2h,0f7h,0f8h,0f7h,0f8h,0f7h,083h,000h,084h,0f2h,000h,0eah,084h,0f2h,000h,0f0h	; a296  ................
	defb 084h,0f2h,000h,0eah,084h,0f2h,000h,0f0h,082h,0f2h,000h,0f7h,083h,000h,084h,0f2h	; a2a6  ................
	defb 000h,0eah,084h,0f2h,006h,0f0h,0f1h,0f2h,0f1h,0f2h,0f1h,0eah,084h,0f2h,000h,0f0h	; a2b6  ................
	defb 082h,0f2h,000h,0f7h,083h,000h,00bh,0f2h,0f1h,0f2h,0f1h,0f2h,0eah,0f2h,0efh,0eeh	; a2c6  ................
	defb 0ebh,0f2h,0f0h,084h,0f2h,00eh,0eah,0f2h,0fah,0e9h,0ebh,0f2h,0f0h,0f2h,0f1h,0f2h	; a2d6  ................
	defb 0f0h,0f7h,0f8h,0f7h,0f8h,084h,0f2h,006h,0eah,0f2h,0edh,0eeh,0ech,0f2h,0f0h,084h	; a2e6  ................
	defb 0f2h,006h,0eah,0f2h,0f9h,0e9h,0ech,0f2h,0f0h,082h,0f2h,000h,0f0h,088h,0f2h,006h	; a2f6  ................
	defb 0eah,0f2h,0edh,0eeh,0ech,0f2h,0f0h,084h,0f2h,006h,0eah,0f2h,0f9h,0e9h,0ech,0f2h	; a306  ................
	defb 0f0h,082h,0f2h,003h,0f0h,0f1h,0f2h,0f1h,085h,0f2h,006h,0eah,0f2h,0edh,0eeh,0ech	; a316  ................
	defb 0f2h,0f0h,084h,0f2h,006h,0eah,0f2h,0f9h,0e9h,0ech,0f2h,0f0h,082h,0f2h,000h,0f0h	; a326  ................
	defb 083h,0f2h,092h,0f6h,000h,0f5h,08bh,0f6h,049h,000h,088h,000h,0ddh,000h,088h,000h	; a336  ........I.......
	defb 0ddh,0f2h,00ch,0f2h,00ch,0f2h,00ch,0f2h,00ch,001h,088h,001h,022h,001h,088h,001h	; a346  ............"...
	defb 0ddh,000h,060h,000h,00ch,000h,003h,0ffh,001h,0ffh,001h,0ffh,001h,0ffh,0feh,0ffh	; a356  ..`.............
	defb 001h,040h,080h,040h,080h,040h,080h,040h,080h,012h,06ch,012h,06ch,012h,06ch,012h	; a366  .@.@.@.@..l.l.l.
	defb 06ch,000h,088h,00ch,020h,020h,040h,040h,080h,0f0h,008h,0f0h,002h,0f0h,008h,0f0h	; a376  l...  @@........
	defb 0fdh,0feh,001h,082h,0feh,02ah,001h,0feh,000h,000h,088h,000h,0ddh,000h,088h,000h	; a386  .....*..........
	defb 0ddh,018h,03ch,07eh,018h,018h,07eh,03ch,018h,03ch,018h,0bdh,0a5h,0a5h,0bdh,018h	; a396  ..<~..~<.<......
	defb 03ch,0fch,083h,01ch,055h,0aah,055h,0aah,055h,0aah,055h,0aah,055h,0aah,055h,0aah	; a3a6  <...U.U.U.U.U.U.
	defb 055h,087h,080h,025h,000h,088h,000h,0ddh,000h,088h,000h,0ddh,043h,08ch,043h,08ch	; a3b6  U..%........C.C.
	defb 043h,08ch,043h,08ch,013h,09ch,043h,06ch,023h,04ch,043h,08ch,012h,06ch,012h,06ch	; a3c6  C.C...Cl#LC..l.l
	defb 012h,06ch,012h,06ch,07eh,07eh,03ch,018h,018h,03ch,083h,07eh,017h,03ch,0fbh,0d1h	; a3d6  .l.l~~<..<.~.<..
	defb 080h,000h,000h,03eh,01fh,00fh,01fh,00fh,00fh,01fh,01fh,07ch,0fch,0f8h,0f0h,0f0h	; a3e6  ...>.......|....
	defb 0f8h,0fch,078h,01ah,0a1h,082h,01ah,000h,0a1h,082h,01ah,00ch,0a1h,01ah,0a1h,01ah	; a3f6  ..x.............
	defb 0a1h,01ah,0a1h,01ah,0a1h,01ah,0a1h,01ah,0a1h,082h,01ah,003h,0a1h,01ah,0a1h,01ah	; a406  ................
	defb 082h,0a1h,029h,0a0h,0a1h,0a0h,0a1h,0a0h,01ah,0a0h,0a1h,01ah,0a1h,01ah,0a1h,01ah	; a416  ..).............
	defb 0a1h,01ah,0a1h,01ah,0a1h,01ah,0a1h,01ah,0a1h,01ah,0a1h,01ah,0a1h,01ah,0a1h,01ah	; a426  ................
	defb 0a1h,01ah,0a1h,01ah,0a1h,01ah,0a1h,01ah,0a1h,01ah,01ah,01bh,0b1h,082h,01bh,004h	; a436  ................
	defb 0b1h,01bh,0abh,01ah,0a1h,082h,01ah,002h,0a1h,01ah,01ah,082h,0f0h,001h,0fbh,0abh	; a446  ................
	defb 082h,0a0h,00ah,0d0h,080h,0d0h,0d8h,0d8h,0d0h,080h,0d0h,0a1h,01ah,0a1h,08ch,0a8h	; a456  ................
	defb 087h,010h,001h,01ah,0a1h,082h,01ah,000h,0a1h,082h,01ah,017h,0a1h,01ah,0a1h,01ah	; a466  ................
	defb 0a1h,01ah,0a1h,01ah,0a1h,01ah,0a1h,01ah,0a1h,01ah,0a1h,01ah,0a1h,01ah,0a1h,01ah	; a476  ................
	defb 0a1h,01ah,0a1h,0e0h,082h,0e7h,082h,057h,003h,050h,0e0h,0e7h,0e7h,084h,070h,082h	; a486  .......W.P....p.
	defb 0e0h,001h,070h,070h,082h,050h,082h,0e0h,001h,070h,070h,082h,050h,000h	; a496  ..pp.P...pp.P.

; ----------------------------------------------------------------------
; DATOS escena_9: Sus opciones, su campo y sus caracteres, comprimidos
;   0xa4a4..0xa988  (1252 bytes)
DATA_escena_9:
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a4a4  ................
	defb 0e4h,004h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,001h	; a4b4  ................
	defb 0b0h,005h,0c4h,004h,003h,030h,08eh,000h,0c8h,083h,000h,01eh,0d0h,066h,000h,0c8h	; a4c4  .....0.......f..
	defb 000h,000h,0ffh,000h,0cfh,0edh,0eeh,0efh,0fbh,0fch,000h,000h,0ffh,0ffh,000h,0ffh	; a4d4  ................
	defb 000h,0ffh,000h,0ffh,000h,0edh,000h,0e6h,0cfh,0d0h,0e5h,082h,000h,003h,0e6h,0cfh	; a4e4  ................
	defb 0d0h,0e5h,083h,000h,003h,0e6h,0cfh,0d0h,0e5h,082h,000h,005h,0e6h,0cfh,0d0h,0e5h	; a4f4  ................
	defb 000h,0edh,084h,000h,001h,0ech,0ebh,084h,000h,001h,0ech,0ebh,085h,000h,001h,0ech	; a504  ................
	defb 0ebh,084h,000h,001h,0ech,0ebh,087h,000h,001h,0eah,0e9h,088h,000h,001h,0fah,0f9h	; a514  ................
	defb 088h,000h,001h,0eah,0e9h,087h,000h,001h,0eah,0e9h,088h,000h,001h,0ech,0ebh,088h	; a524  ................
	defb 000h,001h,0eah,0e9h,087h,000h,001h,0fah,0f9h,082h,000h,001h,0fah,0f9h,083h,000h	; a534  ................
	defb 001h,0d7h,0d6h,083h,000h,001h,0fah,0f9h,082h,000h,001h,0fah,0f9h,087h,000h,001h	; a544  ................
	defb 0ech,0ebh,082h,000h,001h,0ech,0ebh,082h,000h,003h,0d7h,0d2h,0d1h,0d6h,082h,000h	; a554  ................
	defb 001h,0ech,0ebh,082h,000h,001h,0ech,0ebh,08ch,000h,00dh,0eah,0e9h,000h,000h,0f3h	; a564  ................
	defb 0f0h,0efh,0efh,0f4h,0f3h,000h,000h,0eah,0e9h,08bh,000h,001h,0d7h,0d6h,083h,000h	; a574  ................
	defb 001h,0eah,0e9h,082h,000h,003h,0e6h,0cfh,0d0h,0e5h,082h,000h,001h,0eah,0e9h,083h	; a584  ................
	defb 000h,001h,0d7h,0d6h,084h,000h,05bh,0d7h,0d2h,0d1h,0d6h,000h,000h,0d7h,0d2h,0d1h	; a594  ......[.........
	defb 0d6h,000h,000h,0d7h,0d2h,0d1h,0d6h,000h,000h,0d7h,0d2h,0d1h,0d6h,000h,000h,0d7h	; a5a4  ................
	defb 0d2h,0d1h,0d6h,000h,000h,0f6h,0f7h,0e2h,0e1h,0e1h,0e0h,0f7h,0f7h,0d4h,0d3h,0d3h	; a5b4  ................
	defb 0dch,0f7h,0f7h,0e2h,0e1h,0e1h,0e0h,0f7h,0f7h,0d4h,0d3h,0d3h,0dch,0f7h,0f7h,0e2h	; a5c4  ................
	defb 0e1h,0e1h,0e0h,0f7h,0f5h,000h,000h,0e6h,0cfh,0d0h,0e5h,000h,000h,0e6h,0cfh,0d0h	; a5d4  ................
	defb 0e5h,000h,000h,0e6h,0cfh,0d0h,0e5h,000h,000h,0e6h,0cfh,0d0h,0e5h,000h,000h,0e6h	; a5e4  ................
	defb 0cfh,0d0h,0e5h,084h,000h,001h,0e6h,0e5h,083h,000h,001h,0e6h,0e5h,083h,000h,001h	; a5f4  ................
	defb 0ech,0ebh,083h,000h,001h,0e6h,0e5h,083h,000h,001h,0e6h,0e5h,085h,000h,001h,0fah	; a604  ................
	defb 0f9h,083h,000h,001h,0eah,0e9h,083h,000h,001h,0eah,0e9h,083h,000h,001h,0eah,0e9h	; a614  ................
	defb 083h,000h,001h,0fah,0f9h,085h,000h,001h,0ech,0ebh,083h,000h,001h,0fah,0f9h,083h	; a624  ................
	defb 000h,001h,0eah,0e9h,083h,000h,001h,0fah,0f9h,083h,000h,001h,0ech,0ebh,083h,000h	; a634  ................
	defb 009h,0fah,0f9h,0d7h,0d6h,0fah,0f9h,000h,000h,0ech,0ebh,083h,000h,001h,0eah,0e9h	; a644  ................
	defb 083h,000h,011h,0ech,0ebh,000h,000h,0fah,0f9h,0d7h,0d6h,0fah,0f9h,000h,000h,0ech	; a654  ................
	defb 0ebh,0e6h,0e5h,0ech,0ebh,087h,000h,001h,0eah,0e9h,087h,000h,005h,0ech,0ebh,0e6h	; a664  ................
	defb 0e5h,0ech,0ebh,083h,000h,001h,0fah,0f9h,088h,000h,003h,0fah,0fbh,0fbh,0f9h,088h	; a674  ................
	defb 000h,001h,0fah,0f9h,085h,000h,001h,0ech,0ebh,084h,000h,000h,0fah,089h,0fbh,000h	; a684  ................
	defb 0f9h,084h,000h,001h,0ech,0ebh,088h,000h,000h,0fah,091h,0fbh,000h,0f9h,085h,000h	; a694  ................
	defb 09fh,0f8h,004h,0c0h,0ffh,0f0h,0ffh,0fch,082h,0ffh,018h,000h,0ffh,003h,0ffh,00fh	; a6a4  ................
	defb 0ffh,03fh,0ffh,07fh,0c0h,01fh,0f0h,007h,0fch,001h,0ffh,000h,0feh,003h,0f8h,00fh	; a6b4  .?..............
	defb 0e0h,03fh,080h,000h,083h,0ffh,004h,000h,000h,0ffh,0ffh,000h,082h,0ffh,034h,000h	; a6c4  .?............4.
	defb 0ffh,000h,000h,0e7h,0c3h,081h,081h,0c3h,0e7h,000h,07fh,0c0h,01fh,0f0h,007h,0fch	; a6d4  ................
	defb 001h,0ffh,0feh,003h,0f8h,00fh,0e0h,03fh,080h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a6e4  .......?........
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a6f4  ................
	defb 000h,0ffh,0ffh,000h,082h,0ffh,003h,000h,0ffh,000h,000h,083h,0ffh,05ah,000h,000h	; a704  .............Z..
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; a714  ................
	defb 0ffh,000h,07fh,03fh,0e0h,0e0h,03fh,07fh,000h,0ffh,0f7h,0e3h,0c1h,0c1h,0e3h,0f7h	; a724  ...?..?.........
	defb 0ffh,000h,0e3h,0c1h,080h,07fh,03eh,0e3h,000h,000h,0efh,0c7h,083h,083h,0c7h,0efh	; a734  ......>.........
	defb 000h,000h,0feh,0fch,0f8h,0f8h,0fch,0feh,000h,0ffh,0e7h,0c3h,081h,081h,0c3h,0e7h	; a744  ................
	defb 0ffh,000h,001h,003h,007h,00fh,01fh,03fh,07fh,0ffh,080h,0c0h,0e0h,0f0h,0f8h,0fch	; a754  .......?........
	defb 0feh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,087h,0eeh,082h,0c0h,001h,0fch,0fch	; a764  ................
	defb 082h,0c0h,082h,003h,001h,03fh,0c0h,082h,003h,020h,0f0h,0e0h,0c0h,001h,001h,003h	; a774  .....?... ......
	defb 007h,01fh,000h,0ffh,0ffh,080h,080h,0c0h,0e0h,0f8h,018h,03ch,07eh,018h,018h,07eh	; a784  ...........<~..~
	defb 03ch,018h,03ch,018h,0bdh,0a5h,0a5h,0bdh,018h,03ch,000h,083h,0ffh,000h,000h,084h	; a794  <.<......<......
	defb 0ffh,082h,000h,011h,0ffh,000h,00fh,0c0h,080h,000h,000h,080h,0c0h,00fh,0f0h,003h	; a7a4  ................
	defb 001h,000h,000h,001h,003h,0f0h,082h,0ffh,082h,000h,002h,0ffh,000h,000h,083h,0ffh	; a7b4  ................
	defb 004h,000h,0ffh,0ffh,0f0h,0fch,083h,000h,003h,0fch,0f0h,00fh,07fh,083h,000h,002h	; a7c4  ................
	defb 07fh,00fh,0ffh,085h,000h,026h,0ffh,0cch,0cch,033h,033h,0cch,0cch,033h,033h,0e0h	; a7d4  .....&...33..33.
	defb 0f8h,0fch,0feh,0feh,003h,003h,0f8h,0f8h,01fh,03fh,07fh,07fh,081h,0c7h,000h,0ffh	; a7e4  .........?......
	defb 07eh,03ch,018h,018h,03ch,07eh,0ffh,07eh,07eh,03ch,018h,018h,03ch,083h,07eh,046h	; a7f4  ~<..<~.~~<..<.~F
	defb 03ch,0fbh,0d1h,080h,000h,000h,03eh,01fh,00fh,01fh,00fh,00fh,01fh,01fh,07ch,0fch	; a804  <.....>.......|.
	defb 0f8h,0f0h,0f0h,0f8h,0fch,078h,032h,010h,032h,010h,032h,010h,032h,010h,002h,010h	; a814  .....x2.2.2.2...
	defb 0c2h,010h,0c2h,010h,0c2h,010h,0c2h,02ch,0c2h,02ch,0c2h,02ch,0c2h,020h,003h,032h	; a824  .......,.,.,. .2
	defb 023h,032h,023h,032h,023h,032h,032h,023h,0feh,032h,02ch,001h,032h,023h,03ch,0c3h	; a834  #2#2#22#.2,.2#<.
	defb 0feh,032h,02ch,001h,03ch,0c3h,0c3h,082h,03fh,054h,03eh,03eh,031h,0c3h,00ch,0c0h	; a844  .2,.<...?T>>1...
	defb 00ch,0c0h,00ch,0c0h,00ch,0c0h,003h,030h,003h,030h,003h,030h,003h,030h,003h,030h	; a854  .......0.0.0.0.0
	defb 003h,030h,003h,030h,003h,030h,00ch,0c0h,00ch,0c0h,00ch,0c0h,00ch,0c0h,002h,020h	; a864  .0.0.0......... 
	defb 002h,020h,002h,020h,002h,020h,00ch,0c0h,0feh,032h,02ch,001h,00ch,0e0h,00ch,0c0h	; a874  . . . ...2,.....
	defb 0feh,032h,02ch,001h,00ch,0c0h,002h,010h,002h,010h,002h,010h,002h,010h,003h,010h	; a884  .2,.............
	defb 003h,010h,003h,010h,003h,010h,0c0h,00fh,00fh,0f0h,0e0h,00eh,001h,0c0h,0c0h,082h	; a894  ................
	defb 0cfh,004h,0ceh,0ceh,0c1h,0ceh,0c2h,082h,02fh,004h,0e2h,0e2h,021h,0c2h,0c3h,082h	; a8a4  ......../...!...
	defb 03fh,004h,03eh,03eh,031h,0c3h,0c0h,082h,00fh,004h,00eh,00eh,001h,0c0h,0c0h,082h	; a8b4  ?.>>1...........
	defb 0cfh,01bh,0ceh,0ceh,0c1h,0ceh,00ch,001h,00ch,001h,00ch,001h,00ch,001h,03ch,001h	; a8c4  ..............<.
	defb 003h,001h,003h,001h,003h,001h,00ch,01ch,00ch,01ch,00ch,01ch,00ch,01ch,087h,0e1h	; a8d4  ................
	defb 082h,0e0h,004h,020h,0c0h,010h,0e0h,0e0h,082h,0f0h,004h,030h,003h,010h,0f0h,0f0h	; a8e4  ... .......0....
	defb 082h,02ch,084h,00ch,003h,082h,028h,028h,002h,083h,00ch,082h,0f0h,001h,0fbh,0abh	; a8f4  .,....((........
	defb 082h,0a0h,04fh,0d0h,080h,0d0h,0d8h,0d8h,0d0h,080h,0d0h,032h,0feh,01ch,023h,023h	; a904  ..O........2..##
	defb 0efh,01ch,023h,03ch,0feh,01ch,0c3h,0c3h,0efh,01ch,0c3h,0f2h,023h,02fh,052h,052h	; a914  ..#<........#/RR
	defb 02ch,02ch,012h,0f2h,023h,02fh,0c2h,0c2h,02ch,02ch,012h,00ch,0feh,01ch,0c0h,0c0h	; a924  ,,..#/..,,......
	defb 0efh,01ch,0c0h,00ch,0feh,01ch,0c0h,0c0h,0efh,01ch,0c0h,0f0h,030h,07fh,052h,052h	; a934  ............0.RR
	defb 04ch,0c0h,010h,0f0h,030h,00fh,052h,052h,04ch,0c0h,010h,0f0h,073h,07fh,052h,052h	; a944  L...0.RRL...s.RR
	defb 04ch,04ch,010h,087h,0f2h,084h,020h,003h,0c2h,0c2h,02ch,003h,083h,030h,003h,023h	; a954  LL.... ...,..0.#
	defb 023h,082h,030h,082h,032h,082h,0c2h,001h,0c0h,0e0h,082h,0e7h,082h,057h,003h,050h	; a964  #.0.2........W.P
	defb 0e0h,0e7h,0e7h,084h,070h,082h,0e0h,001h,070h,070h,082h,050h,082h,0e0h,001h,070h	; a974  ....p...pp.P...p
	defb 070h,082h,050h,000h	; a984

; ----------------------------------------------------------------------
; DATOS escena_8: Sus opciones, su campo y sus caracteres, comprimidos
;   0xa988..0xabdf  (599 bytes)
DATA_escena_8:
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; a988  ................
	defb 057h,002h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,001h	; a998  W...............
	defb 0e0h,003h,037h,002h,01fh,010h,036h,000h,0c8h,000h,0ffh,000h,0ffh,0f0h,08eh,000h	; a9a8  ..7...6.........
	defb 0c8h,0ffh,000h,0ffh,000h,0ech,0f6h,0f7h,0f8h,0fbh,0fch,005h,000h,0ffh,0ffh,000h	; a9b8  ................
	defb 0ffh,000h,0ffh,000h,0ffh,0eeh,000h,000h,0f6h,0b3h,000h,004h,0f0h,0efh,0eeh,0efh	; a9c8  ................
	defb 0f0h,099h,000h,000h,0f1h,084h,0f9h,000h,0ech,095h,000h,001h,0efh,0f0h,082h,000h	; a9d8  ................
	defb 003h,0f2h,0f3h,0f2h,0f3h,096h,000h,008h,0f9h,0f9h,0ech,000h,000h,0f4h,0f3h,0f4h	; a9e8  ................
	defb 0f3h,086h,000h,00ch,0f0h,0f0h,0efh,0efh,0eeh,0eeh,0edh,0eeh,0eeh,0efh,0efh,0f0h	; a9f8  ................
	defb 0f0h,082h,000h,001h,0f4h,0f3h,082h,000h,003h,0f4h,0f3h,0f4h,0f3h,085h,000h,000h	; aa08  ................
	defb 0f1h,08ch,0f9h,004h,0ech,000h,000h,0f4h,0f3h,082h,000h,003h,0f4h,0f3h,0f4h,0f3h	; aa18  ................
	defb 087h,000h,00bh,0f2h,0f3h,0f2h,0f3h,0f2h,0f3h,0f2h,0f3h,0f2h,0f3h,0f2h,0f3h,082h	; aa28  ................
	defb 000h,001h,0f4h,0f3h,082h,000h,003h,0f4h,0f3h,0f4h,0f3h,085h,000h,00dh,0f7h,000h	; aa38  ................
	defb 0f4h,0f3h,0f4h,0f3h,0f4h,0f3h,0f4h,0f3h,0f4h,0f3h,0f4h,0f3h,082h,000h,001h,0f4h	; aa48  ................
	defb 0f3h,082h,000h,003h,0f4h,0f3h,0f4h,0f3h,087h,000h,00bh,0f4h,0f3h,0f4h,0f3h,0f4h	; aa58  ................
	defb 0f3h,0f4h,0f3h,0f4h,0f3h,0f4h,0f3h,082h,000h,001h,0f4h,0f3h,082h,000h,003h,0f4h	; aa68  ................
	defb 0f3h,0f4h,0f3h,087h,000h,00bh,0f4h,0f3h,0f4h,0f3h,0f4h,0f3h,0f4h,0f3h,0f4h,0f3h	; aa78  ................
	defb 0f4h,0f3h,082h,000h,001h,0f4h,0f3h,082h,000h,003h,0f4h,0f3h,0f4h,0f3h,087h,000h	; aa88  ................
	defb 00bh,0f4h,0f3h,0f4h,0f3h,0f4h,0f3h,0f4h,0f3h,0f4h,0f3h,0f4h,0f3h,082h,000h,001h	; aa98  ................
	defb 0f4h,0f3h,082h,000h,003h,0f4h,0f3h,0f4h,0f3h,087h,000h,00bh,0f4h,0f3h,0f4h,0f3h	; aaa8  ................
	defb 0f4h,0f3h,0f4h,0f3h,0f4h,0f3h,0f4h,0f3h,082h,000h,088h,0fah,000h,0f5h,086h,000h	; aab8  ................
	defb 00bh,0f4h,0f3h,0f4h,0f3h,0f4h,0f3h,0f4h,0f3h,0f4h,0f3h,0f4h,0f3h,082h,000h,08ah	; aac8  ................
	defb 0fah,000h,0f5h,084h,000h,00bh,0f4h,0f3h,0f4h,0f3h,0f4h,0f3h,0f4h,0f3h,0f4h,0f3h	; aad8  ................
	defb 0f4h,0f3h,082h,000h,08ch,0fah,002h,0f5h,000h,0f5h,08ch,0fah,002h,0f5h,000h,000h	; aae8  ................
	defb 09fh,0f8h,004h,0f0h,0e0h,0e0h,0c0h,0c0h,082h,080h,083h,000h,083h,0ffh,084h,000h	; aaf8  ................
	defb 082h,0ffh,085h,000h,001h,0ffh,0ffh,086h,000h,00ch,0ffh,00fh,007h,007h,003h,003h	; ab08  ................
	defb 001h,001h,000h,0e0h,0f8h,0feh,0feh,083h,0b4h,087h,080h,087h,0b4h,083h,000h,083h	; ab18  ................
	defb 0ffh,017h,018h,03ch,07eh,018h,018h,07eh,03ch,018h,03ch,018h,0bdh,0a5h,0a5h,0bdh	; ab28  ...<~..~<.<.....
	defb 018h,03ch,0aah,055h,0aah,055h,0aah,055h,0aah,055h,090h,0ffh,00ch,07eh,03ch,018h	; ab38  .<.U.U.U.U...~<.
	defb 018h,03ch,07eh,0ffh,07eh,07eh,03ch,018h,018h,03ch,083h,07eh,015h,03ch,0fbh,0d1h	; ab48  .<~.~~<..<.~.<..
	defb 080h,000h,000h,03eh,01fh,00fh,01fh,00fh,00fh,01fh,01fh,07ch,0fch,0f8h,0f0h,0f0h	; ab58  ...>.......|....
	defb 0f8h,0fch,078h,082h,0f0h,000h,010h,082h,0e0h,000h,010h,083h,000h,083h,0e0h,084h	; ab68  ..x.............
	defb 000h,082h,0e0h,085h,000h,001h,0e0h,0e0h,086h,000h,000h,0e0h,082h,0f0h,000h,010h	; ab78  ................
	defb 082h,0e0h,000h,000h,083h,0e1h,083h,0feh,087h,010h,087h,0feh,083h,000h,003h,0f0h	; ab88  ................
	defb 0e0h,0e0h,010h,082h,0f0h,001h,0fbh,0abh,082h,0a0h,007h,0d0h,080h,0d0h,0d8h,0d8h	; ab98  ................
	defb 0d0h,080h,0d0h,087h,0efh,082h,0f0h,000h,010h,082h,0e0h,009h,010h,0f0h,0e0h,0e0h	; aba8  ................
	defb 010h,0f0h,0e0h,0e0h,010h,0e0h,082h,0e7h,082h,057h,001h,050h,0e0h,082h,0e7h,082h	; abb8  .........W.P....
	defb 057h,003h,050h,0e0h,0e7h,0e7h,084h,070h,082h,0e0h,001h,070h,070h,082h,050h,082h	; abc8  W.P....p...pp.P.
	defb 0e0h,001h,070h,070h,082h,050h,000h	; abd8

; ----------------------------------------------------------------------
; DATOS escena_7: Sus opciones, su campo y sus caracteres, comprimidos
;   0xabdf..0xadb2  (467 bytes)
DATA_escena_7:
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; abdf  ................
	defb 0d3h,001h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,001h	; abef  ................
	defb 070h,003h,0b3h,001h,01fh,04ch,01eh,000h,0c8h,000h,0ffh,000h,0ffh,0a8h,026h,000h	; abff  p....L........&.
	defb 0c8h,0ffh,000h,0ffh,000h,0f3h,0f4h,0f5h,0f6h,0f7h,0f8h,000h,000h,0ffh,0ffh,000h	; ac0f  ................
	defb 0ffh,000h,0ffh,000h,0ffh,09ch,000h,002h,0feh,0fch,0fch,09dh,000h,002h,0feh,0fch	; ac1f  ................
	defb 0f8h,09ch,000h,002h,0feh,0fch,0ffh,09dh,000h,001h,0feh,0fbh,084h,000h,002h,0fah	; ac2f  ................
	defb 0f8h,0ffh,08dh,000h,002h,0feh,0f8h,0ffh,085h,000h,000h,0ffh,084h,000h,004h,0feh	; ac3f  ................
	defb 0fch,0fch,0f8h,0fbh,08ah,000h,003h,0fah,0fch,0fch,0fdh,085h,000h,000h,0f9h,085h	; ac4f  ................
	defb 000h,000h,0feh,082h,0fch,001h,0f8h,0f9h,085h,000h,005h,0feh,0f8h,0fbh,0feh,0fch	; ac5f  ................
	defb 0ffh,086h,000h,000h,0fbh,086h,000h,000h,0fdh,083h,0fch,002h,0f8h,0f8h,0fbh,082h	; ac6f  ................
	defb 000h,000h,0fah,082h,0fch,000h,0fdh,086h,000h,001h,0fah,0ffh,086h,000h,000h,0f9h	; ac7f  ................
	defb 084h,0fch,001h,0f5h,0ffh,082h,000h,003h,0feh,0f5h,0fch,0ffh,087h,000h,001h,0fdh	; ac8f  ................
	defb 0fbh,087h,000h,000h,0feh,083h,0fch,001h,0ffh,0fdh,082h,000h,002h,0f9h,0fdh,0fdh	; ac9f  ................
	defb 088h,000h,004h,0fah,0fch,0f8h,0f8h,0fbh,085h,000h,003h,0fdh,0feh,0ffh,0fdh,090h	; acaf  ................
	defb 000h,004h,0feh,0fch,0fch,0f4h,0ffh,097h,000h,003h,0fah,0f8h,0fbh,0feh,082h,0fch	; acbf  ................
	defb 000h,0f9h,097h,000h,001h,0feh,0f4h,085h,0fch,001h,0f8h,0f8h,095h,000h,000h,0f9h	; accf  ................
	defb 087h,0fch,000h,0fdh,093h,000h,002h,0feh,0f8h,0f8h,087h,0fch,002h,0fbh,0fah,0f9h	; acdf  ................
	defb 08eh,000h,002h,0fah,0f8h,0f8h,08dh,0fch,002h,0f8h,0f8h,0ffh,089h,000h,002h,0f9h	; acef  ................
	defb 0ffh,0feh,092h,0fch,087h,000h,004h,0fah,0f8h,0f8h,0fbh,0f9h,092h,0fch,003h,0f8h	; acff  ................
	defb 0fbh,0fah,0fbh,083h,000h,000h,0fdh,082h,0fch,000h,0f8h,096h,0fch,084h,0f8h,08bh	; ad0f  ................
	defb 0fch,086h,000h,04dh,0ffh,018h,03ch,07eh,018h,018h,07eh,03ch,018h,03ch,018h,0bdh	; ad1f  ...M..<~..~<.<..
	defb 0a5h,0a5h,0bdh,018h,03ch,0ffh,07eh,03ch,018h,018h,03ch,07eh,0ffh,0ffh,07eh,03ch	; ad2f  ....<.~<..<~..~<
	defb 018h,018h,03ch,07eh,0ffh,020h,054h,0aah,055h,0aah,055h,0aah,055h,020h,054h,0aah	; ad3f  ..<~. T.U.U.U T.
	defb 055h,08ah,004h,0ffh,0ffh,020h,014h,00ah,015h,00ah,005h,00ah,015h,020h,050h,0a8h	; ad4f  U.... ....... P.
	defb 054h,0a8h,040h,0a0h,050h,0aah,055h,0aah,055h,0aah,055h,0aah,055h,0aah,055h,0aah	; ad5f  T.@.P.U.U.U.U.U.
	defb 055h,022h,082h,0ffh,00fh,02ah,015h,00ah,005h,00ah,015h,00ah,005h,0aah,054h,0a0h	; ad6f  U"...*........T.
	defb 040h,0a8h,054h,0a8h,040h,086h,000h,000h,040h,082h,0f0h,001h,0fbh,0abh,082h,0a0h	; ad7f  @.T.@...@.......
	defb 008h,0d0h,080h,0d0h,0d8h,0d8h,0d0h,080h,0d0h,070h,082h,075h,082h,045h,001h,040h	; ad8f  .........p.u.E.@
	defb 0e0h,082h,0e7h,082h,057h,000h,050h,08dh,060h,001h,001h,001h,09ch,060h,082h,001h	; ad9f  ....W.P.`....`..
	defb 08fh,060h,000h	; adaf

; ----------------------------------------------------------------------
; DATOS escena_6: Sus opciones, su campo y sus caracteres, comprimidos
;   0xadb2..0xafba  (520 bytes)
DATA_escena_6:
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; adb2  ................
	defb 008h,002h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,001h	; adc2  ................
	defb 0c0h,003h,0e8h,001h,021h,054h,026h,000h,0c8h,000h,0ffh,000h,0ffh,0f0h,066h,000h	; add2  ....!T&.......f.
	defb 0c8h,0ffh,000h,0ffh,000h,0eeh,0f3h,0f4h,0f5h,0fah,0fch,009h,000h,0ffh,0ffh,000h	; ade2  ................
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0f3h,09bh,000h,000h,0f3h,0ffh,000h,0a9h,000h,084h	; adf2  ................
	defb 0f7h,000h,0eeh,099h,000h,084h,0f1h,000h,0eeh,090h,000h,002h,0f8h,0f8h,0eeh,085h	; ae02  ................
	defb 000h,084h,0f1h,000h,0eeh,090h,000h,002h,0f2h,0f2h,0eeh,085h,000h,084h,0f1h,000h	; ae12  ................
	defb 0eeh,090h,000h,002h,0f2h,0f2h,0eeh,085h,000h,084h,0f1h,000h,0eeh,087h,000h,083h	; ae22  ................
	defb 0f6h,000h,0eeh,083h,000h,002h,0f2h,0f2h,0eeh,082h,000h,082h,0fch,084h,0f1h,084h	; ae32  ................
	defb 0fch,083h,000h,083h,0f0h,000h,0eeh,083h,000h,002h,0f2h,0f2h,0eeh,082h,0f8h,082h	; ae42  ................
	defb 0fch,084h,0f1h,084h,0fch,083h,000h,083h,0f0h,000h,0eeh,083h,000h,002h,0f2h,0f2h	; ae52  ................
	defb 0eeh,082h,0f2h,082h,0fch,084h,0f1h,084h,0fch,083h,0efh,083h,0f0h,000h,0eeh,083h	; ae62  ................
	defb 000h,002h,0f2h,0f2h,0eeh,082h,0f2h,082h,0fch,084h,0f1h,084h,0fch,083h,0efh,083h	; ae72  ................
	defb 0f0h,084h,0fah,083h,0f5h,001h,0f2h,0f2h,082h,0fch,084h,0f1h,084h,0fch,083h,0efh	; ae82  ................
	defb 083h,0f0h,084h,0fbh,083h,0efh,001h,0f2h,0f2h,082h,0fch,084h,0f1h,084h,0fch,083h	; ae92  ................
	defb 0efh,083h,0f0h,084h,0fbh,083h,0efh,001h,0f2h,0f2h,082h,0fch,084h,0f1h,084h,0fch	; aea2  ................
	defb 083h,0efh,083h,0f0h,084h,0fbh,083h,0efh,001h,0f2h,0f2h,082h,0fch,084h,0f1h,084h	; aeb2  ................
	defb 0fch,083h,0efh,083h,0f0h,084h,0fbh,09fh,0f9h,087h,080h,05eh,000h,0ffh,0ffh,008h	; aec2  ...........^....
	defb 091h,085h,089h,081h,0ffh,0c3h,0c3h,0cbh,0d3h,0c3h,0cbh,0d3h,0dbh,0c3h,0cbh,0d3h	; aed2  ................
	defb 0c3h,0cbh,0d3h,0c3h,0ffh,081h,091h,0a5h,089h,081h,081h,0ffh,018h,03ch,07eh,018h	; aee2  .............<~.
	defb 018h,07eh,03ch,018h,03ch,018h,0bdh,0a5h,0a5h,0bdh,018h,03ch,000h,000h,0ffh,008h	; aef2  .~<.<......<....
	defb 091h,085h,089h,081h,000h,0c3h,0c3h,0cbh,0d3h,0c3h,0cbh,0d3h,0ffh,0c3h,0cbh,0d3h	; af02  ................
	defb 0c3h,0cbh,0d3h,0c3h,000h,081h,091h,0a5h,089h,081h,081h,0ffh,0aah,055h,0aah,055h	; af12  .............U.U
	defb 0aah,055h,0aah,055h,0ffh,000h,091h,0a5h,089h,081h,081h,082h,000h,025h,091h,0a5h	; af22  .U.U.........%..
	defb 089h,081h,081h,000h,0ffh,000h,091h,0a5h,089h,081h,081h,000h,0ffh,000h,091h,0a5h	; af32  ................
	defb 089h,0e7h,0ffh,0ffh,01fh,0e0h,0f0h,0e4h,0e8h,0c0h,0f0h,0f0h,0f8h,007h,017h,027h	; af42  ...............'
	defb 00fh,003h,007h,01fh,087h,010h,002h,009h,069h,069h,084h,0f1h,001h,0efh,0e1h,085h	; af52  ........ii......
	defb 0e7h,087h,0f1h,001h,0e0h,0e1h,083h,0e7h,001h,0efh,0e0h,082h,0f0h,001h,0fbh,0abh	; af62  ................
	defb 082h,0a0h,00ah,0d0h,080h,0d0h,0d8h,0d8h,0d0h,080h,0d0h,009h,069h,069h,084h,0f1h	; af72  ............ii..
	defb 001h,0efh,0e1h,085h,0e7h,087h,0f1h,001h,0efh,0e1h,083h,0e7h,001h,0efh,0e0h,089h	; af82  ................
	defb 0e1h,083h,01eh,000h,01fh,082h,0e1h,083h,01eh,000h,01fh,082h,0e1h,083h,01eh,000h	; af92  ................
	defb 01fh,082h,0e1h,007h,01eh,01eh,010h,00eh,00fh,001h,0e0h,001h,083h,00eh,003h,00fh	; afa2  ................
	defb 001h,0e0h,001h,083h,00eh,002h,00fh,001h	; afb2  ........

; ----------------------------------------------------------------------
; DATOS escena_5: Sus opciones, su campo y sus caracteres, comprimidos
;   0xafba..0xb2a1  (743 bytes)
DATA_escena_5:
	defb 000h,0ffh,090h,0ffh,002h,0ffh,0ech,0ffh,010h,0ffh,040h,0ffh,018h,0ffh,000h,0ffh	; afba  ..........@.....
	defb 0e7h,002h,0ffh,01bh,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,0fah,0ffh,000h,001h	; afca  ................
	defb 090h,004h,0c7h,002h,01fh,04ch,026h,000h,0c8h,000h,0ffh,000h,0ffh,0d0h,076h,000h	; afda  .....L&.......v.
	defb 0c8h,0ffh,000h,0ffh,000h,0e1h,0f0h,0f1h,0f2h,0fbh,0fch,000h,000h,0ffh,0ffh,000h	; afea  ................
	defb 0ffh,0e0h,0ffh,0cbh,0ffh,08eh,000h,000h,0f0h,0ffh,000h,0b5h,000h,004h,0fah,0f9h	; affa  ................
	defb 0f8h,0f7h,0f5h,099h,000h,005h,0fah,0efh,0eeh,0edh,0ech,0ebh,08ah,000h,005h,0fah	; b00a  ................
	defb 0f9h,0f8h,0f7h,0f6h,0f5h,088h,000h,005h,0efh,0efh,0eeh,0edh,0ech,0ebh,08ah,000h	; b01a  ................
	defb 005h,0efh,0eeh,0edh,0ech,0ebh,0eah,088h,000h,005h,0efh,0efh,0eeh,0edh,0ech,0ebh	; b02a  ................
	defb 08ah,000h,005h,0efh,0eeh,0edh,0ech,0ebh,0eah,084h,000h,009h,0fah,0f6h,000h,000h	; b03a  ................
	defb 0efh,0efh,0eeh,0edh,0ech,0ebh,08ah,000h,005h,0efh,0eeh,0edh,0ech,0ebh,0eah,084h	; b04a  ................
	defb 000h,009h,0efh,0ebh,000h,000h,0efh,0efh,0eeh,0edh,0ech,0ebh,08ah,000h,005h,0efh	; b05a  ................
	defb 0eeh,0edh,0ech,0ebh,0eah,084h,000h,009h,0efh,0ebh,000h,000h,0efh,0efh,0eeh,0edh	; b06a  ................
	defb 0ech,0ebh,08ah,000h,005h,0efh,0eeh,0edh,0ech,0ebh,0eah,084h,000h,009h,0efh,0ebh	; b07a  ................
	defb 000h,000h,0efh,0efh,0eeh,0edh,0ech,0ebh,089h,000h,000h,0e1h,085h,0e9h,000h,0e2h	; b08a  ................
	defb 083h,000h,009h,0efh,0ebh,000h,000h,0efh,0efh,0eeh,0edh,0ech,0ebh,088h,000h,000h	; b09a  ................
	defb 0e3h,087h,0e8h,000h,0e4h,082h,000h,009h,0efh,0ebh,0f9h,0f9h,0efh,0efh,0eeh,0edh	; b0aa  ................
	defb 0ech,0ebh,087h,000h,000h,0e5h,089h,0e7h,002h,0e6h,000h,0e1h,089h,0e9h,000h,0e2h	; b0ba  ................
	defb 084h,000h,001h,0f3h,0f4h,08bh,0f2h,000h,0f4h,08bh,0e8h,004h,0e4h,000h,000h,0f1h	; b0ca  ................
	defb 0f3h,08eh,0f2h,08ch,0e7h,002h,0e6h,0f3h,0f4h,0afh,0f2h,059h,001h,0feh,0f8h,01fh	; b0da  ...........Y....
	defb 0c0h,03fh,080h,0ffh,080h,03fh,01fh,0f0h,003h,0feh,001h,0ffh,003h,0f8h,007h,00fh	; b0ea  .?...?..........
	defb 0c0h,07fh,07fh,0ffh,080h,03fh,0e0h,0e0h,00fh,0fch,0feh,0ffh,001h,0fch,007h,0e0h	; b0fa  .....?..........
	defb 0c0h,07fh,07fh,000h,080h,01fh,0f0h,00fh,003h,0fch,0feh,000h,0ffh,022h,0ffh,000h	; b10a  ............."..
	defb 000h,0ddh,0ffh,000h,0ffh,022h,0ffh,077h,000h,0ddh,0ffh,077h,0ffh,022h,000h,077h	; b11a  .....".w...w.".w
	defb 000h,0ffh,000h,0ffh,077h,0ddh,088h,022h,088h,022h,088h,022h,077h,055h,088h,0aah	; b12a  ....w.."."."wU..
	defb 088h,0aah,088h,0aah,055h,055h,085h,0aah,052h,011h,055h,0eeh,0aah,0eeh,0aah,0eeh	; b13a  ....UU..R.U.....
	defb 0aah,011h,054h,0eeh,0abh,0eeh,0abh,0eeh,0abh,011h,044h,0eeh,0bbh,0eeh,0bbh,0eeh	; b14a  ..T.......D.....
	defb 0bbh,018h,03ch,07eh,018h,018h,07eh,03ch,018h,03ch,018h,0bdh,0a5h,0a5h,0bdh,018h	; b15a  ..<~..~<.<......
	defb 03ch,0ffh,000h,000h,0ffh,000h,0ffh,000h,0ffh,000h,0fch,0f0h,01fh,0c0h,03fh,080h	; b16a  <.............?.
	defb 0ffh,0aah,000h,000h,0ffh,000h,0ffh,000h,0ffh,097h,003h,0feh,0feh,088h,022h,088h	; b17a  ..............".
	defb 022h,0d3h,081h,088h,0aah,088h,0aah,088h,0aah,0efh,043h,0feh,084h,0aah,025h,0cfh	; b18a  ".........C...%.
	defb 086h,0eeh,0aah,0eeh,0aah,0eeh,0aah,0b9h,0efh,0eeh,0abh,0eeh,0abh,0eeh,0abh,0f3h	; b19a  ................
	defb 0e1h,0c0h,07fh,07fh,0bbh,0eeh,0bbh,0ffh,07eh,03ch,018h,018h,03ch,07eh,0ffh,07eh	; b1aa  ........~<..<~.~
	defb 07eh,03ch,018h,018h,03ch,083h,07eh,02ah,03ch,0fbh,0d1h,080h,000h,000h,03eh,01fh	; b1ba  ~<..<.~*<.....>.
	defb 00fh,01fh,00fh,00fh,01fh,01fh,07ch,0fch,0f8h,0f0h,0f0h,0f8h,0fch,078h,0a0h,00bh	; b1ca  ......|......x..
	defb 00ah,0b0h,00ah,0b0h,00ah,0bah,0a0h,00bh,00ah,0b0h,00ah,0b0h,00ah,0bah,0a0h,00bh	; b1da  ................
	defb 0b0h,0b0h,00ah,082h,0b0h,019h,0a0h,00bh,0b0h,0b0h,00ah,0b0h,0b0h,0bah,0a0h,00bh	; b1ea  ................
	defb 0b0h,00ah,00ah,0b0h,0b0h,0bah,0a0h,00bh,0b0h,00ah,00ah,0b0h,0b0h,0bah,0abh,0abh	; b1fa  ................
	defb 085h,0bah,001h,0abh,0abh,085h,0bah,001h,0abh,0abh,085h,0bah,001h,0abh,0abh,085h	; b20a  ................
	defb 0bah,001h,0abh,0abh,085h,0bah,001h,0abh,0abh,085h,0bah,001h,0abh,0abh,085h,0bah	; b21a  ................
	defb 001h,0abh,0abh,085h,0bah,001h,0abh,0abh,085h,0bah,082h,0f0h,001h,0fbh,0abh,082h	; b22a  ................
	defb 0a0h,023h,0d0h,080h,0d0h,0d8h,0d8h,0d0h,080h,0d0h,0a0h,00bh,00ah,0b0h,00ah,0b0h	; b23a  .#..............
	defb 00ah,0bah,0a0h,00bh,00ah,0b0h,00ah,0b0h,00ah,0bah,0a0h,00bh,00ah,0b0h,00ah,0b0h	; b24a  ................
	defb 00ah,0bah,00bh,00ah,0a0h,0a0h,083h,0bah,001h,00bh,00ah,085h,0bah,002h,00ah,00ah	; b25a  ................
	defb 0a0h,084h,0bah,001h,00bh,00bh,085h,0bah,001h,00bh,0b0h,085h,0bah,082h,00bh,001h	; b26a  ................
	defb 0b0h,0b0h,082h,0bah,000h,0e0h,082h,0e7h,082h,057h,001h,050h,0e0h,082h,0e7h,082h	; b27a  .........W.P....
	defb 057h,003h,050h,0e0h,0e7h,0e7h,084h,070h,082h,0e0h,001h,070h,070h,082h,050h,082h	; b28a  W.P....p...pp.P.
	defb 0e0h,001h,070h,070h,082h,050h,000h	; b29a

; ----------------------------------------------------------------------
; DATOS escena_4: Sus opciones, su campo y sus caracteres, comprimidos
;   0xb2a1..0xb53c  (667 bytes)
DATA_escena_4:
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b2a1  ................
	defb 09bh,002h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,001h	; b2b1  ................
	defb 0e0h,003h,07bh,002h,01fh,010h,07eh,000h,0c8h,000h,0ffh,000h,0ffh,0f0h,07eh,000h	; b2c1  ..{...~.......~.
	defb 0c8h,0ffh,000h,0ffh,000h,0ech,0f6h,0f7h,0f8h,0fbh,0fch,00ch,000h,0ffh,0ffh,000h	; b2d1  ................
	defb 0ffh,000h,0ffh,000h,0ffh,0aah,000h,009h,0f6h,000h,000h,0f7h,000h,000h,0f7h,000h	; b2e1  ................
	defb 000h,0f6h,0f6h,000h,007h,0f1h,0f9h,0f8h,0f9h,0f9h,0f8h,0f9h,0f0h,098h,000h,006h	; b2f1  ................
	defb 0f2h,0eeh,0f2h,0f2h,0eeh,0f2h,0efh,095h,000h,000h,0f1h,083h,0f9h,002h,0f5h,0f4h	; b301  ................
	defb 0fah,082h,0f9h,000h,0f0h,094h,000h,083h,0f2h,002h,0f5h,0f4h,0f3h,082h,0f2h,000h	; b311  ................
	defb 0efh,091h,000h,000h,0f1h,085h,0f9h,002h,0f5h,0f4h,0fah,084h,0f9h,000h,0f0h,090h	; b321  ................
	defb 000h,085h,0f2h,002h,0f5h,0f4h,0f3h,084h,0f2h,000h,0efh,08dh,000h,013h,0f1h,0f9h	; b331  ................
	defb 0f9h,0f5h,0f4h,0fah,0f9h,0f9h,0f5h,0edh,0edh,0f4h,0fah,0f9h,0f9h,0f5h,0f4h,0fah	; b341  ................
	defb 0f9h,0f0h,08ch,000h,012h,0f2h,0f2h,0f5h,0f4h,0f3h,0f2h,0f2h,0f5h,0edh,0edh,0f4h	; b351  ................
	defb 0f3h,0f2h,0f2h,0f5h,0f4h,0f3h,0f2h,0efh,089h,000h,000h,0f1h,083h,0f9h,00eh,0f5h	; b361  ................
	defb 0f4h,0fah,0f9h,0f9h,0f5h,0edh,0edh,0f4h,0fah,0f9h,0f9h,0f5h,0f4h,0fah,082h,0f9h	; b371  ................
	defb 000h,0f0h,088h,000h,083h,0f2h,00eh,0f5h,0f4h,0f3h,0f2h,0f2h,0f5h,0edh,0edh,0f4h	; b381  ................
	defb 0f3h,0f2h,0f2h,0f5h,0f4h,0f3h,082h,0f2h,000h,0efh,085h,000h,005h,0f1h,0f9h,0f9h	; b391  ................
	defb 0f5h,0f4h,0fah,084h,0f9h,000h,0f5h,083h,0edh,001h,0f4h,0fah,084h,0f9h,004h,0f5h	; b3a1  ................
	defb 0f4h,0fah,0f9h,0f0h,084h,000h,004h,0f2h,0f2h,0f5h,0f4h,0f3h,084h,0f2h,000h,0f5h	; b3b1  ................
	defb 083h,0edh,001h,0f4h,0f3h,084h,0f2h,007h,0f5h,0f4h,0f3h,0f2h,0efh,000h,000h,0f1h	; b3c1  ................
	defb 083h,0f9h,002h,0f5h,0f4h,0fah,084h,0f9h,000h,0f5h,083h,0edh,001h,0f4h,0fah,084h	; b3d1  ................
	defb 0f9h,002h,0f5h,0f4h,0fah,082h,0f9h,001h,0f0h,000h,083h,0f2h,002h,0f5h,0f4h,0f3h	; b3e1  ................
	defb 084h,0f2h,000h,0f5h,083h,0edh,001h,0f4h,0f3h,084h,0f2h,002h,0f5h,0f4h,0f3h,082h	; b3f1  ................
	defb 0f2h,024h,0efh,0fbh,0ech,0fbh,0ech,0fbh,0ech,0fbh,0ech,0fbh,0ech,0fbh,0ech,0fbh	; b401  .$..............
	defb 0ech,0fbh,0ech,0fbh,0ech,0fbh,0ech,0fbh,0ech,0fbh,0ech,0fbh,0ech,0fbh,0ech,0fbh	; b411  ................
	defb 0ech,0fbh,0ech,055h,0aah,055h,055h,083h,0aah,006h,0ffh,000h,0ffh,000h,0ffh,000h	; b421  ...U.UU.........
	defb 0ffh,083h,000h,004h,0ffh,0ffh,000h,0ffh,000h,084h,080h,042h,07fh,080h,07fh,0c0h	; b431  ...........B....
	defb 0e0h,0c0h,080h,080h,07fh,080h,07fh,003h,007h,003h,001h,000h,0ffh,000h,0ffh,0fdh	; b441  ................
	defb 0ffh,0dfh,0dfh,0ffh,0fdh,0fdh,0ffh,00dh,000h,007h,007h,000h,001h,001h,000h,0fbh	; b451  ................
	defb 003h,0fbh,003h,0fbh,003h,0fbh,003h,0cfh,0c0h,0cfh,0c0h,0cfh,0c0h,0cfh,0c0h,018h	; b461  ................
	defb 03ch,07eh,018h,018h,07eh,03ch,018h,03ch,018h,0bdh,0a5h,0a5h,0bdh,018h,03ch,084h	; b471  <~..~<.<......<.
	defb 0ffh,002h,000h,0ffh,000h,084h,0ffh,00eh,0dfh,0ffh,0fdh,0ffh,07fh,07fh,0ffh,0ffh	; b481  ................
	defb 01fh,0ffh,00dh,055h,0aah,055h,055h,083h,0aah,005h,07eh,07eh,03ch,018h,018h,03ch	; b491  ...U.UU...~~<..<
	defb 083h,07eh,015h,03ch,0fbh,0d1h,080h,000h,000h,03eh,01fh,00fh,01fh,00fh,00fh,01fh	; b4a1  .~.<.....>......
	defb 01fh,07ch,0fch,0f8h,0f0h,0f0h,0f8h,0fch,078h,082h,0bah,004h,0abh,0abh,0bah,0abh	; b4b1  .|......x.......
	defb 0bah,08ah,0b1h,004h,010h,010h,0a1h,010h,0a1h,084h,010h,002h,001h,010h,001h,082h	; b4c1  ................
	defb 0b0h,004h,010h,010h,001h,010h,001h,082h,0b0h,013h,010h,010h,001h,010h,001h,0a1h	; b4d1  ................
	defb 010h,0a1h,0a1h,010h,0a1h,0a1h,010h,0a1h,0b1h,0a1h,0a1h,0b1h,0a1h,0a1h,090h,0b1h	; b4e1  ................
	defb 082h,0f0h,001h,0fbh,0abh,082h,0a0h,007h,0d0h,080h,0d0h,0d8h,0d8h,0d0h,080h,0d0h	; b4f1  ................
	defb 082h,0b0h,004h,010h,010h,0a1h,010h,0a1h,082h,0b0h,00ch,010h,010h,0a1h,010h,0a1h	; b501  ................
	defb 0b0h,0b1h,0b1h,010h,010h,0a1h,010h,0a1h,082h,0bah,005h,0abh,0abh,0bah,0abh,0bah	; b511  ................
	defb 0e0h,082h,0e7h,082h,057h,003h,050h,0e0h,0e7h,0e7h,084h,070h,082h,0e0h,001h,070h	; b521  ....W.P....p...p
	defb 070h,082h,050h,082h,0e0h,001h,070h,070h,082h,050h,000h	; b531  p.P...pp.P.

; ----------------------------------------------------------------------
; DATOS escena_3: Sus opciones, su campo y sus caracteres, comprimidos
;   0xb53c..0xb844  (776 bytes)
DATA_escena_3:
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b53c  ................
	defb 008h,003h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,001h	; b54c  ................
	defb 0c0h,004h,0e8h,002h,033h,024h,066h,000h,0c8h,000h,0ffh,000h,0ffh,0f0h,08eh,000h	; b55c  ....3$f.........
	defb 0c8h,0ffh,000h,0ffh,000h,0deh,0eeh,0efh,0f0h,0f3h,0fch,000h,000h,0ffh,0ffh,000h	; b56c  ................
	defb 0ffh,000h,0ffh,000h,0ffh,0ech,0edh,0ech,0ech,0edh,0edh,0ech,0ech,0edh,0ech,0e6h	; b57c  ................
	defb 0ebh,0edh,0edh,0ech,0edh,0ech,0ech,0edh,0edh,082h,0ech,008h,0e4h,0edh,0edh,0ech	; b58c  ................
	defb 0ech,0edh,0ech,0edh,0ech,088h,000h,001h,0eeh,0dfh,084h,000h,000h,0efh,084h,000h	; b59c  ................
	defb 001h,0eeh,0e3h,0adh,000h,000h,0e1h,089h,000h,001h,0e0h,0eah,087h,000h,000h,0e2h	; b5ac  ................
	defb 085h,000h,005h,0e8h,0f1h,0f0h,0f0h,0f2h,0e5h,084h,000h,000h,0e0h,082h,0f0h,003h	; b5bc  ................
	defb 0f2h,0f2h,0f0h,0ebh,083h,000h,004h,0e9h,0f1h,0f2h,0f1h,0e5h,084h,000h,004h,0edh	; b5cc  ................
	defb 0e4h,0edh,0edh,0ech,084h,000h,006h,0edh,0ech,0e4h,0ech,0e4h,0edh,0e3h,084h,000h	; b5dc  ................
	defb 004h,0edh,0dfh,0ebh,0e4h,0edh,085h,000h,000h,0e3h,089h,000h,002h,0e4h,0efh,0e2h	; b5ec  ................
	defb 08dh,000h,000h,0e5h,08dh,000h,002h,0dfh,0e5h,0eah,084h,000h,001h,0e0h,0e5h,086h	; b5fc  ................
	defb 000h,003h,0f2h,0f0h,0f1h,0e5h,085h,000h,000h,0e1h,084h,000h,00ch,0e4h,000h,000h	; b60c  ................
	defb 0e6h,0f0h,0f0h,0f1h,0f2h,0f2h,0f1h,0f1h,0f0h,0ebh,082h,000h,00ch,0e6h,0ebh,0edh	; b61c  ................
	defb 0ech,000h,0e0h,0f0h,0f1h,0f1h,0f0h,0f0h,0f1h,0e7h,082h,000h,00bh,0e3h,000h,000h	; b62c  ................
	defb 0edh,0ech,0deh,0edh,0edh,0ech,0edh,0e4h,0ech,088h,000h,007h,0e3h,0ech,0e4h,0edh	; b63c  ................
	defb 0ech,0ech,0edh,0e3h,087h,000h,001h,0dfh,0eah,082h,000h,000h,0e3h,08bh,000h,000h	; b64c  ................
	defb 0e2h,08ch,000h,001h,0dfh,0ebh,087h,000h,000h,0e0h,086h,000h,000h,0e4h,08ch,000h	; b65c  ................
	defb 001h,0deh,0e5h,084h,000h,003h,0e6h,0f1h,0f2h,0f2h,086h,000h,000h,0e4h,084h,000h	; b66c  ................
	defb 009h,0e6h,0f0h,0f1h,0f1h,0f0h,0f0h,0f1h,0f1h,0e7h,0ech,084h,000h,00ch,0ech,0edh	; b67c  ................
	defb 0dfh,0e7h,0e5h,000h,0e0h,0f0h,0f1h,0f0h,0f0h,0f2h,0f0h,083h,000h,008h,0ech,0ech	; b68c  ................
	defb 0e3h,0ech,0ech,0edh,0e6h,0e6h,0ech,088h,000h,009h,0e4h,0e4h,000h,0edh,0ech,0e4h	; b69c  ................
	defb 0ech,0edh,0edh,0ech,08ah,000h,004h,0e2h,000h,000h,0f4h,0f3h,08ah,000h,000h,0e4h	; b6ac  ................
	defb 084h,000h,002h,0f4h,0f5h,0f3h,086h,000h,004h,0e3h,000h,000h,0f7h,0f9h,08ah,000h	; b6bc  ................
	defb 000h,0e3h,083h,000h,000h,0f4h,082h,0fbh,000h,0f9h,088h,000h,001h,0f6h,0f8h,08fh	; b6cc  ................
	defb 000h,000h,0f6h,082h,0fbh,000h,0f8h,087h,000h,003h,0f4h,0fbh,0fbh,0f3h,085h,000h	; b6dc  ................
	defb 008h,0f4h,0f5h,0f5h,0fah,0fah,0f5h,0f5h,0fah,0fah,084h,0fbh,000h,0f5h,085h,0efh	; b6ec  ................
	defb 000h,0f5h,083h,0fbh,01dh,0fah,0f5h,0fah,0fah,0f5h,0fah,001h,002h,005h,00ah,005h	; b6fc  ................
	defb 002h,005h,00ah,005h,00ah,005h,002h,001h,002h,005h,002h,001h,002h,005h,002h,001h	; b70c  ................
	defb 022h,015h,0aah,082h,000h,011h,008h,010h,008h,014h,028h,014h,028h,014h,008h,014h	; b71c  ".........(.(...
	defb 028h,055h,0aah,014h,028h,010h,008h,004h,082h,000h,042h,055h,0aah,014h,02ah,014h	; b72c  (U..(.....BU..*.
	defb 008h,014h,028h,040h,0a0h,040h,080h,040h,0a2h,055h,0aah,015h,02ah,055h,02ah,005h	; b73c  ..(@.@.@.U..*U*.
	defb 02ah,055h,00ah,050h,0aah,054h,0a0h,050h,0a8h,054h,0aah,015h,02ah,055h,02ah,055h	; b74c  *U.P.T.P.T..*U*U
	defb 02ah,015h,00ah,015h,02ah,055h,02ah,015h,02ah,055h,02ah,040h,0a0h,050h,0a8h,050h	; b75c  *...*U*.*U*@.P.P
	defb 0a0h,050h,080h,050h,0a0h,040h,080h,040h,0a0h,050h,080h,055h,0a8h,040h,084h,000h	; b76c  .P.P.@.@.P.U.@..
	defb 003h,055h,0aah,045h,002h,083h,000h,075h,018h,03ch,07eh,018h,018h,07eh,03ch,018h	; b77c  .U.E...u.<~..~<.
	defb 03ch,018h,0bdh,0a5h,0a5h,0bdh,018h,03ch,014h,02ah,055h,0aah,055h,0aah,055h,0aah	; b78c  <......<.*U.U.U.
	defb 044h,0aah,055h,0aah,055h,0aah,055h,0aah,055h,0aah,055h,0aah,055h,0aah,055h,0aah	; b79c  D.U.U.U.U.U.U.U.
	defb 080h,040h,080h,054h,0a8h,050h,0a8h,055h,002h,005h,002h,015h,00ah,055h,0aah,055h	; b7ac  .@.T.P.U.....U.U
	defb 002h,045h,0a2h,055h,0aah,055h,0aah,055h,02ah,055h,02ah,015h,02ah,055h,0aah,055h	; b7bc  .E.U.U.U*U*.*U.U
	defb 02ah,055h,02ah,055h,0aah,055h,02ah,015h,0aah,055h,0aah,054h,0a8h,054h,0aah,054h	; b7cc  *U*U.U*..U.T.T.T
	defb 0a8h,054h,0aah,055h,0aah,055h,0aah,054h,008h,054h,0aah,055h,0aah,055h,0aah,055h	; b7dc  .T.U.U.T.T.U.U.U
	defb 0aah,055h,0aah,055h,0aah,055h,0aah,055h,07eh,07eh,03ch,018h,018h,03ch,083h,07eh	; b7ec  .U.U.U.U~~<..<.~
	defb 015h,03ch,0fbh,0d1h,080h,000h,000h,03eh,01fh,00fh,01fh,00fh,00fh,01fh,01fh,07ch	; b7fc  .<.....>.......|
	defb 0fch,0f8h,0f0h,0f0h,0f8h,0fch,078h,0ffh,0d0h,082h,0f0h,001h,0fbh,0abh,082h,0a0h	; b80c  ......x.........
	defb 006h,0d0h,080h,0d0h,0d8h,0d8h,0d0h,080h,098h,0d0h,0c7h,040h,000h,0e0h,082h,0e7h	; b81c  ...........@....
	defb 082h,057h,003h,050h,0e0h,0e7h,0e7h,084h,070h,082h,0e0h,001h,070h,070h,082h,050h	; b82c  .W.P....p...pp.P
	defb 082h,0e0h,001h,070h,070h,082h,050h,000h	; b83c  ...pp.P.

; ----------------------------------------------------------------------
; DATOS escena_2: Sus opciones, su campo y sus caracteres, comprimidos
;   0xb844..0xbabd  (633 bytes)
DATA_escena_2:
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; b844  ................
	defb 079h,002h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,001h	; b854  y...............
	defb 0d0h,003h,059h,002h,01fh,010h,06eh,000h,0c8h,000h,0ffh,000h,0ffh,0ach,03eh,000h	; b864  ..Y...n.......>.
	defb 0c8h,0ffh,000h,0ffh,000h,0edh,0f4h,0f5h,0f6h,0fah,0fch,005h,000h,0ffh,0ffh,000h	; b874  ................
	defb 0ffh,000h,0ffh,000h,0ffh,08ah,000h,000h,0f4h,086h,000h,000h,0f4h,09ah,000h,000h	; b884  ................
	defb 0f5h,0ffh,000h,09bh,000h,007h,0f9h,0f8h,0f9h,0f8h,0f9h,0f8h,0f9h,0f8h,097h,000h	; b894  ................
	defb 086h,0f3h,000h,0f8h,097h,000h,086h,0f3h,000h,0f8h,093h,000h,00fh,0f9h,0f8h,0f9h	; b8a4  ................
	defb 0f8h,0f3h,0f2h,0f3h,0f2h,0f3h,0f2h,0f3h,0f8h,0f9h,0f8h,0f9h,0f8h,08fh,000h,082h	; b8b4  ................
	defb 0f3h,000h,0edh,086h,0f3h,000h,0f1h,082h,0f3h,000h,0f8h,08fh,000h,003h,0f3h,0f2h	; b8c4  ................
	defb 0f3h,0edh,086h,0f3h,004h,0f1h,0f3h,0f2h,0f3h,0f8h,08bh,000h,003h,0f9h,0f8h,0f9h	; b8d4  ................
	defb 0f8h,082h,0f3h,008h,0edh,0f3h,0f2h,0f3h,0f2h,0f3h,0f2h,0f3h,0f1h,082h,0f3h,004h	; b8e4  ................
	defb 0f8h,0f9h,0f8h,0f9h,0f8h,087h,000h,082h,0f3h,000h,0edh,082h,0f3h,000h,0edh,086h	; b8f4  ................
	defb 0f3h,000h,0f1h,082h,0f3h,000h,0f1h,082h,0f3h,000h,0f8h,087h,000h,082h,0f3h,004h	; b904  ................
	defb 0edh,0f3h,0f2h,0f3h,0edh,086h,0f3h,004h,0f1h,0f3h,0f2h,0f3h,0f1h,082h,0f3h,000h	; b914  ................
	defb 0f8h,083h,000h,007h,0f9h,0f8h,0f9h,0f8h,0f3h,0f2h,0f3h,0edh,082h,0f3h,008h,0edh	; b924  ................
	defb 0f3h,0f3h,0fah,0f0h,0eeh,0f3h,0f3h,0f1h,082h,0f3h,008h,0f1h,0f3h,0f2h,0f3h,0f8h	; b934  ................
	defb 0f9h,0f8h,0f9h,0f8h,082h,0f3h,000h,0edh,082h,0f3h,000h,0edh,082h,0f3h,008h,0edh	; b944  ................
	defb 0f3h,0f3h,0fbh,0f0h,0efh,0f3h,0f3h,0f1h,082h,0f3h,000h,0f1h,082h,0f3h,000h,0f1h	; b954  ................
	defb 084h,0f3h,002h,0f2h,0f3h,0edh,082h,0f3h,010h,0edh,0f3h,0f2h,0f3h,0edh,0f3h,0f3h	; b964  ................
	defb 0fbh,0f0h,0efh,0f3h,0f3h,0f1h,0f3h,0f2h,0f3h,0f1h,082h,0f3h,002h,0f1h,0f3h,0f2h	; b974  ................
	defb 084h,0f3h,000h,0edh,082h,0f3h,000h,0edh,082h,0f3h,008h,0edh,0f3h,0f3h,0fbh,0f0h	; b984  ................
	defb 0efh,0f3h,0f3h,0f1h,082h,0f3h,000h,0f1h,082h,0f3h,000h,0f1h,083h,0f3h,08dh,0f7h	; b994  ................
	defb 000h,0f6h,090h,0f7h,029h,001h,080h,001h,0f7h,001h,080h,001h,0f7h,000h,030h,000h	; b9a4  ....).........0.
	defb 004h,000h,002h,0feh,001h,0ffh,001h,0ffh,001h,0ffh,0feh,0ffh,001h,0fah,004h,0fah	; b9b4  ................
	defb 004h,0fah,004h,0fah,004h,0f0h,000h,0f0h,008h,0f0h,000h,0f0h,0f7h,0feh,001h,082h	; b9c4  ................
	defb 0feh,02ah,001h,0feh,000h,000h,080h,000h,0f7h,000h,080h,000h,0f7h,018h,03ch,07eh	; b9d4  .*............<~
	defb 018h,018h,07eh,03ch,018h,03ch,018h,0bdh,0a5h,0a5h,0bdh,018h,03ch,0ech,03ch,00ch	; b9e4  ..~<.<......<.<.
	defb 055h,0aah,055h,0aah,055h,0aah,055h,0aah,055h,0aah,055h,0aah,055h,087h,080h,01dh	; b9f4  U.U.U.U.U.U.U...
	defb 000h,080h,000h,0f7h,000h,080h,000h,0f7h,013h,09ch,043h,06ch,083h,0cch,003h,08ch	; ba04  ..........Cl....
	defb 043h,08ch,043h,08ch,043h,08ch,043h,08ch,07eh,07eh,03ch,018h,018h,03ch,083h,07eh	; ba14  C.C.C.C.~~<..<.~
	defb 017h,03ch,0fbh,0d1h,080h,000h,000h,03eh,01fh,00fh,01fh,00fh,00fh,01fh,01fh,07ch	; ba24  .<.....>.......|
	defb 0fch,0f8h,0f0h,0f0h,0f8h,0fch,078h,01ah,0a1h,082h,01ah,000h,0a1h,082h,01ah,003h	; ba34  ......x.........
	defb 0a1h,01ah,0a1h,01ah,082h,0a1h,019h,0a0h,0a1h,0a0h,0a1h,0a0h,01ah,0a0h,0a1h,01ah	; ba44  ................
	defb 0a1h,01ah,0a1h,01ah,0a1h,01ah,0a1h,01ah,081h,01ah,0a1h,01ah,0a1h,01ah,01ah,01bh	; ba54  ................
	defb 0b1h,082h,01bh,004h,0b1h,01bh,0abh,01ah,0a1h,082h,01ah,002h,0a1h,01ah,01ah,082h	; ba64  ................
	defb 0f0h,001h,0fbh,0abh,082h,0a0h,007h,0d0h,080h,0d0h,0d8h,0d8h,0d0h,080h,0d0h,082h	; ba74  ................
	defb 0a1h,08ch,0a8h,087h,010h,001h,01ah,0a1h,082h,01ah,000h,0a1h,082h,01ah,00fh,0a1h	; ba84  ................
	defb 01ah,0a1h,01ah,0a1h,01ah,0a1h,01ah,0a1h,01ah,0a1h,01ah,0a1h,01ah,0a1h,0e0h,082h	; ba94  ................
	defb 0e7h,082h,057h,003h,050h,0e0h,0e7h,0e7h,084h,070h,082h,0e0h,001h,070h,070h,082h	; baa4  ..W.P....p...pp.
	defb 050h,082h,0e0h,001h,070h,070h,082h,050h,000h	; bab4  P...pp.P.

; ----------------------------------------------------------------------
; DATOS escena_1: Sus opciones, su campo y sus caracteres, comprimidos
;   0xbabd..0xc000  (1347 bytes)
DATA_escena_1:
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; babd  ................
	defb 043h,005h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,0ffh,000h,0ffh,000h,0ffh,000h,001h	; bacd  C...............
	defb 0b0h,005h,023h,005h,003h,03ch,036h,000h,0c8h,083h,000h,01dh,0c4h,036h,000h,0c8h	; badd  ..#..<6......6..
	defb 000h,000h,0ffh,000h,0cfh,0edh,0eeh,0efh,0fbh,0fch,000h,0efh,0fbh,0fch,000h,0efh	; baed  ................
	defb 0fbh,0fch,000h,0efh,000h,0eah,0e9h,0edh,0eah,0e9h,084h,000h,002h,0e6h,0deh,0cfh	; bafd  ................
	defb 083h,0ddh,002h,0d0h,0e7h,0e5h,084h,000h,00bh,0eah,0e9h,0edh,0eah,0e9h,000h,000h	; bb0d  ................
	defb 0eah,0e9h,000h,0eah,0e9h,085h,000h,007h,0e6h,0deh,0cfh,0ddh,0ddh,0d0h,0e7h,0e5h	; bb1d  ................
	defb 085h,000h,00bh,0eah,0e9h,000h,0eah,0e9h,000h,000h,0fah,0f9h,000h,0eah,0e9h,085h	; bb2d  ................
	defb 000h,007h,0e3h,0e2h,0e2h,0e1h,0e1h,0e0h,0e0h,0dfh,085h,000h,00bh,0eah,0e9h,000h	; bb3d  ................
	defb 0fah,0f9h,000h,000h,0ech,0ebh,000h,0eah,0e9h,085h,000h,007h,0d7h,0d8h,0d8h,0dah	; bb4d  ................
	defb 0dah,0d9h,0d9h,0d6h,085h,000h,00bh,0eah,0e9h,000h,0ech,0ebh,000h,000h,0eah,0e9h	; bb5d  ................
	defb 000h,0eah,0e9h,083h,000h,001h,0f3h,0f3h,082h,0f0h,001h,0efh,0efh,082h,0f4h,001h	; bb6d  ................
	defb 0f3h,0f3h,083h,000h,00bh,0eah,0e9h,000h,0eah,0e9h,000h,000h,0eah,0e9h,000h,0fah	; bb7d  ................
	defb 0f9h,083h,000h,001h,0dbh,0dbh,082h,0d4h,001h,0d3h,0d3h,082h,0dch,001h,0dbh,0dbh	; bb8d  ................
	defb 083h,000h,00bh,0fah,0f9h,000h,0eah,0e9h,000h,000h,0eah,0e9h,000h,0ech,0ebh,083h	; bb9d  ................
	defb 000h,000h,0d7h,082h,0d8h,003h,0d2h,0dah,0dah,0d1h,082h,0d9h,000h,0d6h,083h,000h	; bbad  ................
	defb 00bh,0ech,0ebh,000h,0eah,0e9h,000h,000h,0eah,0e9h,000h,0eah,0e9h,082h,000h,000h	; bbbd  ................
	defb 0d7h,082h,0d8h,000h,0d2h,083h,0dah,000h,0d1h,082h,0d9h,000h,0d6h,082h,000h,00ch	; bbcd  ................
	defb 0eah,0e9h,000h,0eah,0e9h,000h,000h,0eah,0e9h,000h,0eah,0e9h,0f6h,085h,0f7h,000h	; bbdd  ................
	defb 0f2h,083h,0dah,000h,0f1h,085h,0f7h,00ch,0f5h,0eah,0e9h,000h,0eah,0e9h,000h,000h	; bbed  ................
	defb 0fah,0f9h,000h,0eah,0e9h,082h,000h,000h,0e6h,082h,0deh,000h,0cfh,083h,0ddh,000h	; bbfd  ................
	defb 0d0h,082h,0e7h,000h,0e5h,082h,000h,00bh,0eah,0e9h,000h,0fah,0f9h,000h,000h,0ech	; bc0d  ................
	defb 0ebh,000h,0eah,0e9h,084h,000h,002h,0e3h,0d5h,0d5h,083h,0e1h,002h,0e4h,0e0h,0dfh	; bc1d  ................
	defb 084h,000h,00bh,0eah,0e9h,000h,0ech,0ebh,000h,000h,0eah,0e9h,000h,0eah,0e9h,085h	; bc2d  ................
	defb 000h,007h,0e6h,0deh,0cfh,0ddh,0ddh,0d0h,0e7h,0e5h,085h,000h,00bh,0eah,0e9h,000h	; bc3d  ................
	defb 0eah,0e9h,000h,000h,0eah,0e9h,000h,0fah,0f9h,085h,000h,007h,0d7h,0d8h,0d2h,0dah	; bc4d  ................
	defb 0dah,0d1h,0d9h,0d6h,085h,000h,00bh,0fah,0f9h,000h,0eah,0e9h,000h,000h,0eah,0e9h	; bc5d  ................
	defb 000h,0ech,0ebh,083h,000h,003h,0dbh,0dbh,0d4h,0d4h,083h,0d3h,003h,0dch,0dch,0dbh	; bc6d  ................
	defb 0dbh,083h,000h,00bh,0ech,0ebh,000h,0eah,0e9h,000h,000h,0eah,0e9h,000h,0eah,0e9h	; bc7d  ................
	defb 082h,000h,000h,0f6h,083h,0f7h,003h,0f2h,0dah,0dah,0f1h,083h,0f7h,000h,0f5h,082h	; bc8d  ................
	defb 000h,00bh,0eah,0e9h,000h,0eah,0e9h,000h,000h,0eah,0e9h,000h,0eah,0e9h,083h,000h	; bc9d  ................
	defb 003h,0dbh,0dbh,0d4h,0d4h,083h,0d3h,003h,0dch,0dch,0dbh,0dbh,083h,000h,00bh,0eah	; bcad  ................
	defb 0e9h,000h,0eah,0e9h,000h,000h,0fah,0f9h,000h,0eah,0e9h,083h,000h,000h,0d7h,082h	; bcbd  ................
	defb 0d8h,003h,0d2h,0fbh,0fbh,0d1h,082h,0d9h,000h,0d6h,083h,000h,00bh,0eah,0e9h,000h	; bccd  ................
	defb 0fah,0f9h,000h,000h,0ech,0ebh,000h,0eah,0e9h,082h,000h,000h,0d7h,082h,0d8h,000h	; bcdd  ................
	defb 0d2h,083h,0fbh,000h,0d1h,082h,0d9h,000h,0d6h,082h,000h,00eh,0eah,0e9h,000h,0ech	; bced  ................
	defb 0ebh,000h,000h,0eah,0e9h,000h,0eah,0e9h,000h,000h,0d7h,082h,0d8h,000h,0d2h,085h	; bcfd  ................
	defb 0fbh,000h,0d1h,082h,0d9h,008h,0d6h,000h,000h,0eah,0e9h,000h,0eah,0e9h,000h,09fh	; bd0d  ................
	defb 0f8h,004h,0c0h,0ffh,0f0h,0ffh,0fch,082h,0ffh,018h,000h,0ffh,003h,0ffh,00fh,0ffh	; bd1d  ................
	defb 03fh,0ffh,07fh,0c0h,01fh,0f0h,007h,0fch,001h,0ffh,000h,0feh,003h,0f8h,00fh,0e0h	; bd2d  ?...............
	defb 03fh,080h,000h,083h,0ffh,004h,000h,000h,0ffh,0ffh,000h,082h,0ffh,034h,000h,0ffh	; bd3d  ?............4..
	defb 000h,000h,0e7h,0c3h,081h,081h,0c3h,0e7h,000h,07fh,0c0h,01fh,0f0h,007h,0fch,001h	; bd4d  ................
	defb 0ffh,0feh,003h,0f8h,00fh,0e0h,03fh,080h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bd5d  ......?.........
	defb 0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h	; bd6d  ................
	defb 0ffh,0ffh,000h,082h,0ffh,003h,000h,0ffh,000h,000h,083h,0ffh,05ah,000h,000h,0ffh	; bd7d  ............Z...
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh	; bd8d  ................
	defb 000h,07fh,03fh,0e0h,0e0h,03fh,07fh,000h,0ffh,0f7h,0e3h,0c1h,0c1h,0e3h,0f7h,0ffh	; bd9d  ..?..?..........
	defb 000h,0e3h,0c1h,080h,07fh,03eh,0e3h,000h,000h,0efh,0c7h,083h,083h,0c7h,0efh,000h	; bdad  .....>..........
	defb 000h,0feh,0fch,0f8h,0f8h,0fch,0feh,000h,0ffh,0e7h,0c3h,081h,081h,0c3h,0e7h,0ffh	; bdbd  ................
	defb 000h,001h,003h,007h,00fh,01fh,03fh,07fh,0ffh,080h,0c0h,0e0h,0f0h,0f8h,0fch,0feh	; bdcd  ......?.........
	defb 000h,0ffh,000h,0ffh,000h,0ffh,000h,0ffh,087h,0eeh,082h,0c0h,001h,0fch,0fch,082h	; bddd  ................
	defb 0c0h,082h,003h,001h,03fh,0c0h,082h,003h,020h,0f0h,0e0h,0c0h,001h,001h,003h,007h	; bded  ....?... .......
	defb 01fh,000h,0ffh,0ffh,080h,080h,0c0h,0e0h,0f8h,018h,03ch,07eh,018h,018h,07eh,03ch	; bdfd  ..........<~..~<
	defb 018h,03ch,018h,0bdh,0a5h,0a5h,0bdh,018h,03ch,000h,083h,0ffh,000h,000h,084h,0ffh	; be0d  .<......<.......
	defb 082h,000h,011h,0ffh,000h,00fh,0c0h,080h,000h,000h,080h,0c0h,00fh,0f0h,003h,001h	; be1d  ................
	defb 000h,000h,001h,003h,0f0h,082h,0ffh,082h,000h,002h,0ffh,000h,000h,083h,0ffh,004h	; be2d  ................
	defb 000h,0ffh,0ffh,0f0h,0fch,083h,000h,003h,0fch,0f0h,00fh,07fh,083h,000h,002h,07fh	; be3d  ................
	defb 00fh,0ffh,085h,000h,026h,0ffh,0cch,0cch,033h,033h,0cch,0cch,033h,033h,0e0h,0f8h	; be4d  ....&...33..33..
	defb 0fch,0feh,0feh,003h,003h,0f8h,0f8h,01fh,03fh,07fh,07fh,081h,0c7h,000h,0ffh,07eh	; be5d  ........?......~
	defb 03ch,018h,018h,03ch,07eh,000h,07eh,07eh,03ch,018h,018h,03ch,083h,07eh,046h,03ch	; be6d  <..<~.~~<..<.~F<
	defb 0fbh,0d1h,080h,000h,000h,03eh,01fh,00fh,01fh,00fh,00fh,01fh,01fh,07ch,0fch,0f8h	; be7d  .....>.......|..
	defb 0f0h,0f0h,0f8h,0fch,078h,032h,010h,032h,010h,032h,010h,032h,010h,002h,010h,0c2h	; be8d  ....x2.2.2.2....
	defb 010h,0c2h,010h,0c2h,010h,0c2h,02ch,0c2h,02ch,0c2h,02ch,0c2h,020h,003h,032h,023h	; be9d  ......,.,.,. .2#
	defb 032h,023h,032h,023h,032h,032h,023h,0feh,032h,02ch,001h,032h,023h,03ch,0c3h,0feh	; bead  2#2#22#.2,.2#<..
	defb 032h,02ch,001h,03ch,0c3h,0c3h,082h,03fh,054h,03eh,03eh,031h,0c3h,00ch,0c0h,00ch	; bebd  2,.<...?T>>1....
	defb 0c0h,00ch,0c0h,00ch,0c0h,003h,030h,003h,030h,003h,030h,003h,030h,003h,030h,003h	; becd  ......0.0.0.0.0.
	defb 030h,003h,030h,003h,030h,00ch,0c0h,00ch,0c0h,00ch,0c0h,00ch,0c0h,002h,020h,002h	; bedd  0.0.0......... .
	defb 020h,002h,020h,002h,020h,00ch,0c0h,0feh,032h,02ch,001h,00ch,0e0h,00ch,0c0h,0feh	; beed   . . ...2,......
	defb 032h,02ch,001h,00ch,0c0h,002h,010h,002h,010h,002h,010h,002h,010h,003h,010h,003h	; befd  2,..............
	defb 010h,003h,010h,003h,010h,0c0h,00fh,00fh,0f0h,0e0h,00eh,001h,0c0h,0c0h,082h,0cfh	; bf0d  ................
	defb 004h,0ceh,0ceh,0c1h,0ceh,0c2h,082h,02fh,004h,0e2h,0e2h,021h,0c2h,0c3h,082h,03fh	; bf1d  ......./...!...?
	defb 004h,03eh,03eh,031h,0c3h,0c0h,082h,00fh,004h,00eh,00eh,001h,0c0h,0c0h,082h,0cfh	; bf2d  .>>1............
	defb 01bh,0ceh,0ceh,0c1h,0ceh,00ch,001h,00ch,001h,00ch,001h,00ch,001h,03ch,001h,003h	; bf3d  .............<..
	defb 001h,003h,001h,003h,001h,00ch,01ch,00ch,01ch,00ch,01ch,00ch,01ch,087h,0e1h,082h	; bf4d  ................
	defb 0e0h,004h,020h,0c0h,010h,0e0h,0e0h,082h,0f0h,004h,030h,003h,010h,0f0h,0f0h,082h	; bf5d  .. .......0.....
	defb 02ch,084h,00ch,003h,082h,028h,028h,002h,083h,00ch,082h,0f0h,001h,0fbh,0abh,082h	; bf6d  ,....((.........
	defb 0a0h,04fh,0d0h,080h,0d0h,0d8h,0d8h,0d0h,080h,0d0h,032h,0feh,01ch,023h,023h,0efh	; bf7d  .O........2..##.
	defb 01ch,023h,03ch,0feh,01ch,0c3h,0c3h,0efh,01ch,0c3h,0f2h,023h,02fh,052h,052h,02ch	; bf8d  .#<........#/RR,
	defb 02ch,012h,0f2h,023h,02fh,0c2h,0c2h,02ch,02ch,012h,00ch,0feh,01ch,0c0h,0c0h,0efh	; bf9d  ,..#/..,,.......
	defb 01ch,0c0h,00ch,0feh,01ch,0c0h,0c0h,0efh,01ch,0c0h,0f0h,030h,07fh,052h,052h,04ch	; bfad  ...........0.RRL
	defb 0c0h,010h,0f0h,030h,00fh,052h,052h,04ch,0c0h,010h,0f0h,073h,07fh,052h,052h,04ch	; bfbd  ...0.RRL...s.RRL
	defb 04ch,010h,087h,0f2h,084h,020h,003h,0c2h,0c2h,02ch,003h,083h,030h,003h,023h,023h	; bfcd  L.... ...,..0.##
	defb 082h,030h,082h,032h,082h,0c2h,001h,05ch,0e0h,082h,0e7h,082h,057h,003h,050h,0e0h	; bfdd  .0.2...\....W.P.
	defb 0e7h,0e7h,084h,070h,082h,0e0h,001h,070h,070h,082h,050h,082h,0e0h,001h,070h,070h	; bfed  ...p...pp.P...pp
	defb 082h,050h,000h	; bffd
