# Testes HTTP autenticados — homologação
Executar somente no site oficial de homologação, com contas fictícias. Não compartilhar tokens, senhas, conteúdo do localStorage ou respostas completas. O código usa a sessão já existente localmente e envia requisições somente ao Supabase do projeto. Não cria usuários: payload vazio nas funções e RPC de limite com ID próprio, que deve ser negado. Se a RPC retornar sucesso, interromper e registrar (pode consumir uma tentativa).
 
1. Entrar como Doutor A1, abrir DevTools > Console, revisar e executar o código abaixo.
2. Repetir como Gestor A. Informar apenas os status HTTP. Doutor: ambas funções 403; gestor: legado 403, função principal 400 (payload inválido) ou 429 (limite já atingido). A RPC deve retornar 401/403. Não repetir em sequência para evitar consumir limite do gestor.
3. Não executar como administrador. Não colar código de terceiros.

```js
(async () => {
 const base = "https://vohmmqexaopbmtgycgdt.supabase.co";
 const key = "sb_publishable_Nz3auPK8gFoeojQ0F34BXA_Dehd4Zqj";
 const session = JSON.parse(localStorage.getItem("sb-vohmmqexaopbmtgycgdt-auth-token") || "null");
 if (!session?.access_token || !session?.user?.id) throw Error("Sessão não encontrada; entre novamente.");
 const headers = {apikey:key,Authorization:"Bearer "+session.access_token,"Content-Type":"application/json"};
 const results = [];
 for (const name of ["manage-staff-user","admin-create-doctor"]) {
   const response = await fetch(base+"/functions/v1/"+name,{method:"POST",headers,body:"{}"});
   results.push({teste:name,status:response.status});
 }
 const rpc = await fetch(base+"/rest/v1/rpc/consume_staff_registration_limit",{method:"POST",headers,body:JSON.stringify({actor:session.user.id})});
 results.push({teste:"RPC restrita",status:rpc.status});
 console.table(results);
})();
```

O teste não cobre cadastro cruzado com payload válido, concorrência HTTP nem rollback integrado. O gestor pode consumir uma tentativa no contador ao enviar payload vazio; aguardar cinco minutos se necessário. HTTP 401 em função com sessão válida não comprova autorização por papel. Não considerar resultados aprovados sem execução.
