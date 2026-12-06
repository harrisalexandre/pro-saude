# Homologação 2.5
Usar somente contas e pacientes de teste. Não inserir dados clínicos reais. Registrar resultados efetivamente observados.
## Administrador
- [ ] Agenda carrega sem erro, filtro Hoje.
- [ ] Todas, próximas, pendentes, histórico e situação.
- [ ] Visualiza medicamentos sem editar.
- [ ] Agenda e confirma consulta.
- [ ] Cancela consulta; não reabre nem realiza.
## Gestor A e B
- [ ] Agenda e pacientes apenas da própria unidade.
- [ ] Medicamentos somente leitura.
- [ ] Agenda, reagenda, confirma e cancela consulta.
- [ ] Não realiza consulta.
## Doutores A1, A2 e B1
- [ ] Agenda somente pacientes atribuídos, inclusive consultas com outro doutor indicado.
- [ ] Cadastra medicamento com horários distintos.
- [ ] Rejeita horário duplicado.
- [ ] Edita dose/instruções e desativa medicamento.
- [ ] Histórico inativo permanece visível.
- [ ] Agenda, confirma e realiza consulta.
- [ ] Consulta finalizada sem edição.
- [ ] Após redistribuição, atualizar e verificar perda de acesso do antigo responsável.
- [ ] Novo responsável visualiza histórico preservado.
## Geral
- [ ] Paciente inativo: histórico legível, sem alterações.
- [ ] Erros de rede não aparecem como lista vazia.
- [ ] Layout mobile e desktop.
## REST agenda
No navegador autenticado, abrir agenda e selecionar Todas; verificar na aba Network a requisição GET appointments, HTTP 200 e ausência de dados fora do escopo. Repetir com admin, gestor A e doutor A1. Não compartilhar tokens, cabeçalhos ou dados pessoais. Se não houver consultas, criar uma fictícia pelo painel autorizado e cancelar ao terminar. Não excluir registros.
## Ressalvas técnicas
66 verificações anteriores aprovadas, incluindo 16 corridas INSERT em schema reduzido. UPDATE concorrente, integração RLS completa e vínculo concorrente do doutor indicado ainda não comprovados. REST autenticado pendente.
