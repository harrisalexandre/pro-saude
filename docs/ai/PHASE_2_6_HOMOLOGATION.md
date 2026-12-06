# Homologação simplificada — familiares e cuidadores
Usar exclusivamente dados fictícios. Não usar dados clínicos reais.
## Roteiro manual (pendente)
1. Admin cadastra cuidador com e-mail de teste e senha inicial.
2. Admin seleciona cuidador e paciente ativo; cria vínculo.
3. Cuidador entra: antes da autorização não vê convite nem dados clínicos.
4. Admin registra autorização fictícia com referência DEMO-001.
5. Cuidador atualiza, aceita convite e seleciona paciente.
6. Doutor atribuído cadastra medicamento e consulta fictícios; cuidador atualiza e visualiza apenas campos mínimos.
7. Gestor de outra ESF não vê vínculo; cuidador não vê outro paciente.
8. Admin revoga; cuidador atualiza ou aguarda atualização em aba visível; dados deixam de aparecer.
9. Repetir com recusa do convite e revogação pelo cuidador.
10. Conferir login, troca de conta e layout móvel.
## Evidências automatizadas
Deploy 47718404389 e workflow 47718404347 aprovados. Workflow legado testa somente migrations de fundação/integridade, não a API clínica completa. Quatro verificações negativas SQL da API clínica aprovadas anteriormente. Não considerar roteiro manual executado.
