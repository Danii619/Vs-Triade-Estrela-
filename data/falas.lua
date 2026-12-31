-- falas.lua | Vs Tríade Estrela: ida pra June Party
-- t = início aproximado no áudio original (s) | d = duração (s)
-- quem = personagem que fala (sprite) | audio = trecho da transcrição (sounds/)
-- gravar = true -> fala nova do Danii, ainda não gravada (sem áudio)
-- cond = true   -> só entra se o final for no fim da festa
-- opc = true    -> opcional
-- exp = cara do retrato (lista em scripts/dialogo.lua); sem exp usa a normal

local falas = {

  casa = {
    tipo = "cutscene", caixa = "casa",
    linhas = {
      {t=0.5,  d=1.3, nome="Danii", quem="danii", audio="dialogo/linhas/linha_01", txt="Ô galerinha, tá todo mundo pronto?"},
      {t=1.8,  d=1.3, nome="Danii", quem="danii", audio="dialogo/linhas/linha_02", txt="Vambora, tá na hora da festa."},
      {t=3.1,  d=0.9, nome="Kin",   quem="kin",   audio="dialogo/linhas/linha_03", txt="Danii, sem sacanagem."},
      {t=4.0,  d=1.4, nome="Kin",   quem="kin",   audio="dialogo/linhas/linha_04", txt="Faz isso comigo não."},
      {t=5.4,  d=3.8, nome="Kin",   quem="kin",   audio="dialogo/linhas/linha_05", txt="Eu não sei se eu te admiro por te conhecer ou eu tenho vergonha por isso."},
      {t=9.2,  d=2.4, nome="Kin",   quem="kin",   audio="dialogo/linhas/linha_06", txt="Por que raios um festival de música?"},
      {t=11.6, d=0.8, nome="Danii", quem="danii", audio="dialogo/linhas/linha_07", txt="Porque é massa, pô."},
      {t=12.4, d=1.6, nome="Danii", quem="danii", audio="dialogo/linhas/linha_08", txt="Vamo lá, Kin, só essa vez."},
      {t=14.0, d=1.0, nome="Danii", quem="danii", audio="dialogo/linhas/linha_09", txt="Ah, cê quer saber?"},
      {t=15.0, d=0.6, nome="Danii", quem="danii", audio="dialogo/linhas/linha_10", txt="Eu vou."},
      {t=15.6, d=1.1, nome="Danii", quem="danii", audio="dialogo/linhas/linha_11", txt="Se cê quiser ficar aí, pode ficar."},
      {t=16.7, d=1.7, nome="Kin",   quem="kin",   audio="dialogo/linhas/linha_12", txt="Se você quer muito ir, então vamo depressa."},
      {t=19.0, d=2.6, nome="Kin",   quem="kin",   audio="dialogo/linhas/linha_13", txt="Eu não quero me atrasar, senão você vai me encher muito a paciência."},
      {t=21.6, d=3.6, nome="Jade",  quem="jade",  audio="dialogo/linhas/linha_14", txt="Ô duplinha dinâmica, são dez pras sete, o negócio começa às sete e vinte."},
      {t=25.2, d=1.5, nome="Jade",  quem="jade",  audio="dialogo/linhas/linha_15", txt="Vocês pretendem chegar quando?"},
    }
  },

  saida = {
    tipo = "cutscene", caixa = "casa",
    sfx = {"porta", "motor", "carro_saindo"},
    linhas = {
      {d=1.5, nome="Danii", quem="danii", txt="Calma, já tô indo!", gravar=true},
    }
  },

  carro1 = {
    tipo = "dialogo", caixa = "carro",
    linhas = {
      {t=31.0, d=3.7, nome="Kin",   quem="kin",   audio="dialogo/linhas/linha_16", txt="Cara, o Modernão fala tanto que ele parece o burro do Shrek."},
      {t=34.7, d=5.2, nome="João",  quem="joao", exp="indignado",  audio="dialogo/linhas/linha_17", txt="Bom, pelo menos eu não fiquei cantando essa idiotice de Capitão Modernão a viagem inteira."},
      {t=39.9, d=1.0, nome="Danii", quem="danii", audio="dialogo/linhas/linha_18", txt="Tudo certo aí no fundo?"},
      {t=40.9, d=1.2, nome="Danii", quem="danii", audio="dialogo/linhas/linha_19", txt="Ô Kin, tá aí?"},
      {t=42.1, d=3.1, nome="Kin",   quem="kin",   audio="dialogo/linhas/linha_20", txt="Moderno, eu conseguiria responder numa boa, cara, mas eu prefiro ficar quieto."},
      {t=45.2, d=1.8, nome="Kin",   quem="kin",   audio="dialogo/linhas/linha_21", txt="Na hora de rir, vocês me excluem."},
      {t=47.0, d=1.3, nome="João",  quem="joao", exp="zoando",  audio="dialogo/linhas/linha_22", txt="Excluir nada, Walker."},
      {t=48.3, d=2.6, nome="João",  quem="joao", exp="zoando",  audio="dialogo/linhas/linha_23", txt="Tu não aguenta dois minutos de resenha e se isola."},
      {t=50.9, d=5.0, nome="João",  quem="joao", exp="zoando",  audio="dialogo/linhas/linha_24", txt="Aí, no meu tempo de quartel, ih, neguin com essa tua marra caía no primeiro atacante."},
      {t=55.9, d=2.4, nome="Kin",   quem="kin",   audio="dialogo/linhas/linha_25", txt="Eu vou te derrubar!", grito=true},
      {d=2.0, nome="Danii", quem="danii", txt="Ei, ei, sem briga no meu carro!", gravar=true, opc=true},
      {t=58.3, d=1.5, nome="Jade",  quem="jade",  audio="dialogo/linhas/linha_26", txt="João, para de provocar o Kin."},
      {t=59.8, d=2.1, nome="Jade",  quem="jade",  audio="dialogo/linhas/linha_27", txt="Kin, para de cair na provocação."},
      {t=61.9, d=1.5, nome="Jade",  quem="jade",  audio="dialogo/linhas/linha_28", txt="Vocês são dois idiotas."},
      {t=63.4, d=0.9, nome="João",  quem="joao", exp="indignado",  audio="dialogo/linhas/linha_29", txt="Ô, olha o respeito, hein?"},
      {t=64.3, d=4.9, nome="João",  quem="joao", exp="indignado",  audio="dialogo/linhas/linha_30", txt="Eu posso ter sido expulso do exército, sim, mas eu ainda sou o chefe por ser o mais velho."},
      {t=69.2, d=4.6, nome="Jade",  quem="jade",  audio="dialogo/linhas/linha_31", txt="Vocês dois conseguem passar cinco minutos no mesmo banco sem começar uma guerra?"},
      {t=73.8, d=1.0, nome="João",  quem="joao",  audio="dialogo/linhas/linha_32", txt="Aí, eu tô quietinho."},
    }
  },

  carro2 = {
    tipo = "dialogo", caixa = "carro",
    linhas = {
      {t=75.5, d=2.8, nome="João",  quem="joao", exp="zoando",  audio="dialogo/linhas/linha_33", txt="Falô, esse moleque que é frouxo e fica retrucando."},
      {t=78.3, d=0.9, nome="Kin",   quem="kin",   audio="dialogo/linhas/linha_34", txt="Ai, olha pra mim, eu sou Modernão."},
      {t=79.2, d=1.1, nome="João",  quem="joao", exp="zoando",  audio="dialogo/linhas/linha_35", txt="Parece mais o Pica-Pau."},
      {d=1.0, nome="Danii", quem="danii", txt="(risada)", gravar=true, opc=true},
      {t=80.3, d=1.7, nome="Kin",   quem="kin",   audio="dialogo/linhas/linha_36", txt="Aí, eu sou bem Moderno."},
    }
  },

  estrada = {
    tipo = "cutscene", caixa = "carro",
    linhas = {
      {d=0.5, nome="Danii", quem="danii", txt="Ihhh!", gravar=true},
      {t=82.9, d=2.1, nome="Jade",  quem="jade",  audio="dialogo/linhas/linha_37", txt="Danii, pelo amor de Deus, olha pra estrada."},
      {t=85.0, d=2.6, nome="Jade",  quem="jade",  audio="dialogo/linhas/linha_38", txt="Eu não quero chegar na June Party de ambulância."},
      {d=2.0, nome="Danii", quem="danii", txt="Calma, tá sob controle!", gravar=true},
    }
  },

  chegada = {
    tipo = "cutscene", caixa = "june_party",
    linhas = {
      {d=2.0, nome="Danii", quem="danii", txt="Chegamos! Todo mundo vivo?", gravar=true},
      {t=87.6, d=2.9, nome="Jade", quem="jade", audio="dialogo/linhas/linha_39", txt="Kin, deixa o João em paz, a gente acabou de chegar."},
    }
  },

  bar = {
    tipo = "dialogo", caixa = "june_party",
    linhas = {
      {d=2.2, nome="João",  quem="joao", exp="zoando",  txt="Ô Danii, chega mais! Guardei um lugar pra tu.", gravar=true},
      {d=1.4, nome="Danii", quem="danii", txt="Opa! Tem o quê aí?", gravar=true},
      {d=2.6, nome="João",  quem="joao",  txt="Guaraná. Tu tá dirigindo, não bebe outra coisa.", gravar=true},
      {d=2.4, nome="Kin",   quem="kin",   txt="Depois de hoje, nem dirigir ele devia.", gravar=true},
      {d=1.4, nome="Jade",  quem="jade",  txt="Nem me lembra.", gravar=true},
      {d=2.2, nome="João",  quem="joao", exp="zoando",  txt="Bora fazer assim: quem cantar pior paga a conta.", gravar=true},
      {d=2.2, nome="Danii", quem="danii", txt="Então já vai abrindo a carteira, Modernão.", gravar=true},
    }
  },

  final = {
    tipo = "dialogo", caixa = "june_party",
    linhas = {
      {d=1.5, nome="Danii", quem="danii", txt="Só mais uma música, vai!", gravar=true, cond=true},
      {t=91.2,  d=2.4, nome="Jade", quem="jade",  audio="dialogo/linhas/linha_40", txt="Dessa vez eu vou ter que concordar com você, Kin."},
      {t=93.6,  d=3.5, nome="Jade", quem="jade",  audio="dialogo/linhas/linha_41", txt="Por mais que eu queira ouvir uma última música, eu quero ir embora, Danii."},
      {t=98.3,  d=3.5, nome="João", quem="joao",  audio="dialogo/linhas/linha_42", txt="Pela primeira vez na vida, eu sou obrigado a concordar com o Walker."},
      {t=101.8, d=3.6, nome="João", quem="joao",  audio="dialogo/linhas/linha_43", txt="Olha, se bobear, eu reviro os meus olhos de tão cansado que eu tô."},
      {d=2.0, nome="Danii", quem="danii", txt="Ah, tá bom... vamos.", gravar=true, cond=true},
      {t=106.3, d=0.5, nome="João", quem="joao", audio="dialogo/linhas/linha_44", txt="Vamo ralar."},
    }
  },
}

return falas
