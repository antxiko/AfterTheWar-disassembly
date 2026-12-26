# After the War (Dinamic, MSX, cinta de dos caras) - desensamblado
#
# Cada cara es una parte del juego: un cargador en BASIC y cinco BIN (slots, scr, A1, A2 y A3). Los dos primeros son iguales en las dos.
# tools/modulos.py dice que trozo de la cinta es cada listado y donde se ejecuta.
#
# Las cintas no se distribuyen: hacen falta en la raiz, afterwar_a.tsx y afterwar_b.tsx.

TSX_A = afterwar_a.tsx
TSX_B = afterwar_b.tsx
SHA_A = 9eb6be20cdfebc88e4b0a9b3a561d1b66cdac8e405e382db390e416705a8a0a3
SHA_B = 76c88a2e0d70da19e03b9c1b49a2fef1665cad06f48a0d971f628e3ffd50c466
SRC   = src
WORK  = work
W     = $(WORK)
SYMS  = $(W)/msx.sym
PY   ?= python3
PYIMG ?= /c/Users/Antxiko/AppData/Local/Programs/Python/Python313/python.exe
MSX_BIOS ?= C:/Users/Antxiko/Documents/openMSX/share/systemroms/vg8020_basic-bios1.rom
SALIDA ?= $(W)/web
export MSX_BIOS WORK W

MODS = ranuras pantalla traslado_1 traslado_2 traslado_3a mudanza_a datos_a programa_a sobra_a traslado_3b mudanza_b datos_b programa_b sobra_b
ORG_ranuras     = 0x9000
ORG_pantalla    = 0x8800
ORG_traslado_1  = 0x88B8
ORG_traslado_2  = 0x88B8
ORG_traslado_3a = 0x88B8
ORG_mudanza_a   = 0xDC0F
ORG_datos_a     = 0x4000
ORG_programa_a  = 0xB5A4
ORG_sobra_a     = 0xC8D6
ORG_traslado_3b = 0x88B8
ORG_mudanza_b   = 0xDCF0
ORG_datos_b     = 0x4000
ORG_programa_b  = 0xB3B0
ORG_sobra_b     = 0xC8D6
TIT_ranuras     = AFTER THE WAR - MSX (Dinamic) - buscar la RAM (igual en las dos caras)
TIT_pantalla    = AFTER THE WAR - MSX (Dinamic) - la pantalla de carga (igual en las dos caras)
TIT_traslado_1  = AFTER THE WAR - MSX (Dinamic) - el principio del fichero A1 (igual en las dos caras)
TIT_traslado_2  = AFTER THE WAR - MSX (Dinamic) - el principio del fichero A2 (igual en las dos caras)
TIT_traslado_3a = AFTER THE WAR - MSX (Dinamic) - el principio del fichero A3 (cara A)
TIT_mudanza_a   = AFTER THE WAR - MSX (Dinamic) - la mudanza final (cara A)
TIT_datos_a     = AFTER THE WAR - MSX (Dinamic) - dibujos, mapas y sonidos de la primera parte (cara A)
TIT_programa_a  = AFTER THE WAR - MSX (Dinamic) - el programa de la primera parte (cara A)
TIT_sobra_a     = AFTER THE WAR - MSX (Dinamic) - los dos bytes que sobran (cara A)
TIT_traslado_3b = AFTER THE WAR - MSX (Dinamic) - el principio del fichero A3 (cara B)
TIT_mudanza_b   = AFTER THE WAR - MSX (Dinamic) - la mudanza final (cara B)
TIT_datos_b     = AFTER THE WAR - MSX (Dinamic) - dibujos, mapas y sonidos de la segunda parte (cara B)
TIT_programa_b  = AFTER THE WAR - MSX (Dinamic) - el programa de la segunda parte (cara B)
TIT_sobra_b     = AFTER THE WAR - MSX (Dinamic) - los dos bytes que sobran (cara B)

.PHONY: all cinta trace listado verify sanity densidad test test_juego imagenes gif sonidos coteja

all: listado verify sanity

$(TSX_A) $(TSX_B):
	@echo " Falta $@, y este repositorio NO la distribuye. Es After the War (Dinamic) para MSX, una cara por fichero."
	@echo "     sha256 cara A: $(SHA_A)"
	@echo "     sha256 cara B: $(SHA_B)"
	@false

cinta: $(W)/.cinta
$(W)/.cinta: $(TSX_A) $(TSX_B) tools/tsx_parse.py tools/monta_cintas.py tools/modulos.py
	@echo "$(SHA_A)  $(TSX_A)" | shasum -a 256 -c -
	@echo "$(SHA_B)  $(TSX_B)" | shasum -a 256 -c -
	@$(PY) tools/tsx_parse.py $(TSX_A) $(W)/cinta_a --manifest >/dev/null
	@$(PY) tools/tsx_parse.py $(TSX_B) $(W)/cinta_b --manifest >/dev/null
	@$(PY) tools/monta_cintas.py prepara
	@touch $@

# Los datos y el programa de cada parte estan juntos en la memoria: se trazan juntos.
trace: $(W)/.traza
$(W)/.traza: $(W)/.cinta $(wildcard $(SRC)/*.entries) $(wildcard $(SRC)/*.nocode) tools/z80trace.py tools/traza.py
	$(PY) tools/traza.py
	@touch $@

# Las notas de cada listado, de lo escrito a mano (src/*.mano).
$(W)/.notas: $(W)/.traza $(wildcard $(SRC)/*.mano) tools/anota.py tools/condiciones.py tools/piezas.py tools/formatos.py
	$(PY) tools/piezas.py
	$(PY) tools/anota.py
	@touch $@

$(SRC)/%.asm: $(W)/.notas tools/mkasm.py
	$(PY) tools/mkasm.py $(W)/$*.raw $(ORG_$*) $(W)/$*.trace.json $(SRC)/$*.notes $(SYMS) $@ "$(TIT_$*)"

listado: $(MODS:%=$(SRC)/%.asm)

# Los listados dan los ficheros, y con ellos se montan las dos cintas enteras.
verify: listado
	@mkdir -p $(W)/monta
	@for m in $(MODS); do sh tools/verify_build.sh $(SRC)/$$m.asm $(W)/$$m.raw - sin $(W)/monta || exit 1; done
	@echo "== las dos cintas, montadas con lo reensamblado =="
	@$(PY) tools/monta_cintas.py monta $(W)/monta

# Lo que el reensamblado NO puede cazar: que unos datos se esten leyendo como codigo, o que un byte no este explicado.
sanity: listado
	@for m in $(MODS); do echo "================ $$m"; \
	  $(PY) tools/check_trace.py $(W)/$$m.trace.json $(SRC)/$$m.nocode && \
	  JUEGO=$$m $(PY) tools/check_datos_como_codigo.py $(W) $(SRC) && \
	  $(PY) tools/check_entradas.py $(SRC)/$$m.entries $(SRC)/$$m.notes $(SRC)/$$m.nocode && \
	  $(PY) tools/check_notas.py $(SRC)/$$m.notes $(SRC)/$$m.asm && \
	  $(PY) tools/valida_c.py $(SRC)/$$m.asm $(SRC)/$$m.notes && \
	  $(PY) tools/presupuesto.py $(W) $(SRC) $$m || exit 1; done

densidad:
	@for m in $(MODS); do echo "== $$m"; $(PY) tools/densidad.py $(SRC)/$$m.asm; done

test:
	@$(PY) -m unittest tests.test_listado -v

# ---------------------------------------------------------------------------
# Lo que sale de leer y ejecutar la cinta. Necesitan PIL, numpy y lameenc (PYIMG), gcc y, menos las imagenes, la BIOS de un MSX1.
# ---------------------------------------------------------------------------
test_juego: listado
	$(PYIMG) -m unittest tests.test_juego -v

imagenes: cinta
	$(PYIMG) tools/imagenes.py $(SALIDA)/imagenes
	$(PYIMG) tools/mapas.py $(SALIDA)/imagenes

gif: cinta
	$(PYIMG) tools/escenas.py $(SALIDA)/gif

sonidos: cinta
	$(PYIMG) tools/sonidos.py $(SALIDA)/audio

coteja: cinta
	$(PYIMG) tools/coteja.py

JEKYLL ?= C:/msys64/mingw64/bin/ruby C:/msys64/mingw64/bin/jekyll
web:
	python3 tools/jekyll.py docs
	python3 tools/make_web.py docs/imagenes docs/index.html en
	python3 tools/make_web.py docs/imagenes docs/es/index.html es
	rm -rf $(WORK)/_site
	$(JEKYLL) build -s docs -d $(WORK)/_site
	python3 tools/check_enlaces.py $(WORK)/_site

.PHONY: web
