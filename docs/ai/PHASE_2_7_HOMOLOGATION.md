# Homologação 2.7 — Área do idoso

Dados exclusivamente fictícios. Nenhum teste manual abaixo foi executado nesta rodada. Build anterior 47721912831 aprovado; novo build pendente.

| ID | Cenário | Resultado esperado | Estado |
|---|---|---|---|
| I01 | Admin cria acesso para paciente ativo | Conta e associação únicas | Pendente |
| I02 | Cadastro duplicado ou falha parcial | Sem segunda associação nem conta órfã | Pendente |
| I03 | Login idoso e troca de conta | Painel correto, sem dados da sessão anterior | Pendente |
| I04 | Dois idosos com prescrições distintas | Cada um vê somente seus dados | Pendente |
| I05 | Confirmar horário passado do dia | Um registro com autoria e hora servidor | Pendente |
| I06 | Repetir confirmação simultaneamente | Um registro apenas | Pendente |
| I07 | Horário futuro, dia anterior ou medicamento alheio | Rejeição | Pendente |
| I08 | Consultas próprias e histórico | Dados corretos, sem notas internas | Pendente |
| I09 | Vínculo ativo, pendente e revogado | Somente autorizado e aceito ativo | Pendente |
| I10 | Inativar perfil, paciente ou ESF | RPCs não retornam dados protegidos | Pendente |
| I11 | Rede indisponível | Erro distinto de vazio | Pendente |
| I12 | Teclado, zoom 200%, tela estreita e leitor de tela | Navegação, foco e leitura adequados | Pendente |
| I13 | Regressão admin, ESF, doctor, caregiver | Fluxos anteriores preservados | Pendente |

Limites: sem correção de tomada, sem registros retroativos, sem SOS real, sem revogação instantânea de dados já exibidos. Não utilizar dados reais. Não declarar homologação aprovada sem evidência.
