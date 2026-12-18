# Makefile - TP4 Chorin-Temam (FreeFem++)
#   make                          calcul de reference avec fenetres (Re=100, dt=0.01, N=40)
#   make run Re=400 dt=0.005 N=64 un calcul avec d'autres parametres
#   make batch                    meme chose sans fenetres
#   make etude_Re / etude_dt / etude_N / etudes   series pour Q2.4
#   make semi                     schema semi-implicite couple
#   make clean                    supprime les sorties

FF   ?= FreeFem++
SRC  ?= chorin_temam.edp
SEMI ?= semi_implicite.edp

Re ?= 100
dt ?= 0.01
N  ?= 40

RE_LIST ?= 100 400 1000
DT_LIST ?= 0.05 0.02 0.01 0.005
N_LIST  ?= 10 20 40 64

LOGDIR := logs

.PHONY: all run batch etude_Re etude_dt etude_N etudes semi clean

all: run

run:
	$(FF) $(SRC) -Re $(Re) -dt $(dt) -N $(N)

batch: | $(LOGDIR)
	$(FF) -nw -ns $(SRC) -Re $(Re) -dt $(dt) -N $(N) > $(LOGDIR)/run_Re$(Re)_N$(N)_dt$(dt).log 2>&1
	@grep -E "CPU|psi" $(LOGDIR)/run_Re$(Re)_N$(N)_dt$(dt).log

etude_Re: | $(LOGDIR)
	@for r in $(RE_LIST); do \
	  echo "== Re=$$r  N=$(N)  dt=$(dt)"; \
	  $(FF) -nw -ns $(SRC) -Re $$r -dt $(dt) -N $(N) > $(LOGDIR)/Re$$r.log 2>&1 || exit 1; \
	  grep -E "CPU|psi" $(LOGDIR)/Re$$r.log; \
	done

etude_dt: | $(LOGDIR)
	@for d in $(DT_LIST); do \
	  echo "== dt=$$d  Re=$(Re)  N=$(N)"; \
	  $(FF) -nw -ns $(SRC) -Re $(Re) -dt $$d -N $(N) > $(LOGDIR)/dt$$d.log 2>&1 || exit 1; \
	  grep -E "CPU|psi" $(LOGDIR)/dt$$d.log; \
	done

etude_N: | $(LOGDIR)
	@for n in $(N_LIST); do \
	  echo "== N=$$n  Re=$(Re)  dt=$(dt)"; \
	  $(FF) -nw -ns $(SRC) -Re $(Re) -dt $(dt) -N $$n > $(LOGDIR)/N$$n.log 2>&1 || exit 1; \
	  grep -E "CPU|psi" $(LOGDIR)/N$$n.log; \
	done

etudes: etude_Re etude_dt etude_N

semi:
	$(FF) $(SEMI)

$(LOGDIR):
	mkdir -p $@

clean:
	rm -f energie_div*.txt profils*.txt *.eps
	rm -rf $(LOGDIR)