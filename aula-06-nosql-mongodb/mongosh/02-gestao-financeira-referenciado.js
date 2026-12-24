// Aula 06 - Banco de um sistema de GESTÃO FINANCEIRA com relacionamento REFERENCIADO (normalized)
// GABARITO DE REFERÊNCIA feito para este repositório (não é um arquivo entregue pelo Diego): serve de modelo
// para o exercício dos slides com as coleções empresa, usuarios, clientes, fornecedores, contas_receber e contas_pagar.
//
// COMO EXECUTAR:  mongosh --file 02-gestao-financeira-referenciado.js
//
// Decisões:
//  * Relacionamento referenciado = parecido com chave estrangeira: contas_receber guarda cliente_id e
//    contas_pagar guarda fornecedor_id. Para o script poder ser repetido, os clientes, fornecedores e contas
//    têm _id numérico definido por nós (os slides sugerem fazer um find() para descobrir os ObjectId e depois
//    um updateOne por conta; com _id fixo o passo de descoberta não é necessário).
//  * Datas como texto AAAA-MM-DD (ordenam corretamente como texto).
//  * O campo "senha" segue o enunciado, mas aqui só há textos de demonstração. Em um sistema real guarda-se o
//    hash da senha (bcrypt ou argon2), nunca o texto puro.

// ---------- 1. Criar as coleções e os dados ----------
use('gestao_financeira');
db.dropDatabase();
use('gestao_financeira');

// empresa: somente 1 documento
db.empresa.insertOne({
  razao_social: "Calçados Exemplo Ltda", nome_fantasia: "Exemplo Calçados", cnpj: "00.000.000/0001-00",
  email: "contato@exemplo.com", telefone: "3733330000",
  endereco: { rua: "Rua das Indústrias", numero: 500, cidade: "Nova Serrana", estado: "MG", cep: "35519-000" }
});

// usuarios: 3 documentos, com o campo booleano "ativo"
db.usuarios.insertMany([
  { email: "admin@exemplo.com",      senha: "senha_demo_admin",      ativo: true },
  { email: "financeiro@exemplo.com", senha: "senha_demo_financeiro", ativo: true },
  { email: "estagio@exemplo.com",    senha: "senha_demo_estagio",    ativo: false }
]);

// clientes: 5 documentos, com data do cadastro
db.clientes.insertMany([
  { _id: 1, nome: "Mercado Bom Preço",   cnpj_cpf: "11.111.111/0001-11", email: "bompreco@exemplo.com",  telefone: "3733331111",
    endereco: { rua: "Rua 1", numero: 10, cidade: "Nova Serrana",  estado: "MG", cep: "35519-001" }, data_cadastro: "2025-01-10" },
  { _id: 2, nome: "Loja Passo Certo",    cnpj_cpf: "22.222.222/0001-22", email: "passocerto@exemplo.com", telefone: "3733332222",
    endereco: { rua: "Rua 2", numero: 20, cidade: "Divinópolis",   estado: "MG", cep: "35500-002" }, data_cadastro: "2025-02-15" },
  { _id: 3, nome: "Sapataria Central",   cnpj_cpf: "33.333.333/0001-33", email: "central@exemplo.com",    telefone: "3133333333",
    endereco: { rua: "Rua 3", numero: 30, cidade: "Belo Horizonte", estado: "MG", cep: "30110-003" }, data_cadastro: "2025-03-01" },
  { _id: 4, nome: "Maria Aparecida",     cnpj_cpf: "444.444.444-44",     email: "maria.ap@exemplo.com",   telefone: "3733334444",
    endereco: { rua: "Rua 4", numero: 40, cidade: "Nova Serrana",  estado: "MG", cep: "35519-004" }, data_cadastro: "2025-03-20" },
  { _id: 5, nome: "Boutique do Pé",      cnpj_cpf: "55.555.555/0001-55", email: "boutique@exemplo.com",   telefone: "3733335555",
    endereco: { rua: "Rua 5", numero: 50, cidade: "Pará de Minas", estado: "MG", cep: "35660-005" }, data_cadastro: "2025-04-05" }
]);

// fornecedores: 5 documentos, com data do cadastro
db.fornecedores.insertMany([
  { _id: 1, nome: "Couro Sul Ltda",        cnpj: "66.666.666/0001-66", email: "couro@exemplo.com",     telefone: "5133336666",
    endereco: { rua: "Av. 1", numero: 100, cidade: "Novo Hamburgo", estado: "RS", cep: "93500-001" }, data_cadastro: "2024-11-05" },
  { _id: 2, nome: "Solados do Brasil",     cnpj: "77.777.777/0001-77", email: "solados@exemplo.com",   telefone: "1633337777",
    endereco: { rua: "Av. 2", numero: 200, cidade: "Franca",        estado: "SP", cep: "14400-002" }, data_cadastro: "2024-12-12" },
  { _id: 3, nome: "Embalagens Minas",      cnpj: "88.888.888/0001-88", email: "embalagens@exemplo.com", telefone: "3733338888",
    endereco: { rua: "Av. 3", numero: 300, cidade: "Nova Serrana",  estado: "MG", cep: "35519-003" }, data_cadastro: "2025-01-20" },
  { _id: 4, nome: "Energia Mineira S.A.",  cnpj: "99.999.999/0001-99", email: "energia@exemplo.com",   telefone: "0800000000",
    endereco: { rua: "Av. 4", numero: 400, cidade: "Belo Horizonte", estado: "MG", cep: "30110-004" }, data_cadastro: "2025-02-02" },
  { _id: 5, nome: "Transportes Rápido",    cnpj: "10.101.010/0001-10", email: "transportes@exemplo.com", telefone: "3733339999",
    endereco: { rua: "Av. 5", numero: 500, cidade: "Divinópolis",   estado: "MG", cep: "35500-005" }, data_cadastro: "2025-03-15" }
]);

// contas_receber: 5 lançamentos, datas e valores diferentes, status "aberto"
db.contas_receber.insertMany([
  { _id: 1, cliente_id: 1, data_lancamento: "2025-05-01", data_vencimento: "2025-05-30", valor_receber: 1500.00, status: "aberto" },
  { _id: 2, cliente_id: 2, data_lancamento: "2025-05-03", data_vencimento: "2025-06-05", valor_receber: 820.50,  status: "aberto" },
  { _id: 3, cliente_id: 3, data_lancamento: "2025-05-10", data_vencimento: "2025-06-10", valor_receber: 3200.00, status: "aberto" },
  { _id: 4, cliente_id: 4, data_lancamento: "2025-05-15", data_vencimento: "2025-06-15", valor_receber: 410.90,  status: "aberto" },
  { _id: 5, cliente_id: 5, data_lancamento: "2025-05-20", data_vencimento: "2025-06-20", valor_receber: 2750.00, status: "aberto" }
]);

// contas_pagar: 7 lançamentos, datas e valores diferentes, status "aberto"
db.contas_pagar.insertMany([
  { _id: 1, fornecedor_id: 1, data_lancamento: "2025-05-02", data_vencimento: "2025-05-25", valor_pagar: 4200.00, status: "aberto" },
  { _id: 2, fornecedor_id: 2, data_lancamento: "2025-05-04", data_vencimento: "2025-05-28", valor_pagar: 1800.00, status: "aberto" },
  { _id: 3, fornecedor_id: 3, data_lancamento: "2025-05-06", data_vencimento: "2025-06-02", valor_pagar: 650.00,  status: "aberto" },
  { _id: 4, fornecedor_id: 4, data_lancamento: "2025-05-08", data_vencimento: "2025-06-02", valor_pagar: 980.75,  status: "aberto" },
  { _id: 5, fornecedor_id: 5, data_lancamento: "2025-05-12", data_vencimento: "2025-06-08", valor_pagar: 720.00,  status: "aberto" },
  { _id: 6, fornecedor_id: 1, data_lancamento: "2025-05-18", data_vencimento: "2025-06-18", valor_pagar: 3900.00, status: "aberto" },
  { _id: 7, fornecedor_id: 3, data_lancamento: "2025-05-22", data_vencimento: "2025-06-22", valor_pagar: 410.00,  status: "aberto" }
]);

// ---------- 2. E-mail de todos os usuários ativos ----------
print("2) e-mails dos usuários ativos");
printjson(db.usuarios.find({ ativo: true }, { _id: 0, email: 1 }).toArray());

// ---------- 3. Clientes por ordem crescente de nome ----------
print("3) clientes em ordem crescente de nome");
printjson(db.clientes.find({}, { _id: 0, nome: 1 }).sort({ nome: 1 }).toArray());

// ---------- 4. Fornecedores por ordem decrescente de data do cadastro ----------
print("4) fornecedores por data de cadastro, do mais novo ao mais antigo");
printjson(db.fornecedores.find({}, { _id: 0, nome: 1, data_cadastro: 1 }).sort({ data_cadastro: -1 }).toArray());

// ---------- 5. Pagar duas contas a receber (1 e 3): status "pago" + objeto "pagamento" ----------
db.contas_receber.updateOne({ _id: 1 }, { $set: { status: "pago",
  pagamento: { data_pagamento: "2025-05-29", forma_pagamento: "dinheiro",        valor_pagamento: 1500.00 } } });
db.contas_receber.updateOne({ _id: 3 }, { $set: { status: "pago",
  pagamento: { data_pagamento: "2025-06-09", forma_pagamento: "cartão de crédito", valor_pagamento: 3200.00 } } });

// ---------- 6. Nome do cliente, vencimento e valor das contas a receber em ABERTO ----------
// Como o relacionamento é referenciado, o nome do cliente está em outra coleção: $lookup faz o "join".
print("6) contas a receber em aberto, com o nome do cliente");
printjson(db.contas_receber.aggregate([
  { $match: { status: "aberto" } },
  { $lookup: { from: "clientes", localField: "cliente_id", foreignField: "_id", as: "cliente" } },
  { $unwind: "$cliente" },
  { $project: { _id: 0, cliente: "$cliente.nome", data_vencimento: 1, valor_receber: 1 } },
  { $sort: { data_vencimento: 1 } }
]).toArray());

// ---------- 7. Pagar três contas a pagar (1, 2 e 4) ----------
db.contas_pagar.updateOne({ _id: 1 }, { $set: { status: "pago",
  pagamento: { data_pagamento: "2025-05-24", forma_pagamento: "transferência", valor_pagamento: 4200.00 } } });
db.contas_pagar.updateOne({ _id: 2 }, { $set: { status: "pago",
  pagamento: { data_pagamento: "2025-05-28", forma_pagamento: "boleto",        valor_pagamento: 1800.00 } } });
db.contas_pagar.updateOne({ _id: 4 }, { $set: { status: "pago",
  pagamento: { data_pagamento: "2025-06-01", forma_pagamento: "dinheiro",      valor_pagamento: 980.75 } } });

// ---------- 8. Nome do fornecedor, vencimento e valor das contas com status "pago" ----------
// O enunciado diz "contas a receber", mas fornecedor só se liga a contas_PAGAR (contas a receber ligam a clientes).
// Por isso a consulta principal é feita em contas_pagar; a versão para contas a receber (com o cliente) vem em seguida.
print("8) contas a pagar pagas, com o nome do fornecedor");
printjson(db.contas_pagar.aggregate([
  { $match: { status: "pago" } },
  { $lookup: { from: "fornecedores", localField: "fornecedor_id", foreignField: "_id", as: "fornecedor" } },
  { $unwind: "$fornecedor" },
  { $project: { _id: 0, fornecedor: "$fornecedor.nome", data_vencimento: 1, valor_pagar: 1 } },
  { $sort: { data_vencimento: 1 } }
]).toArray());

print("8b) (variação) contas a receber pagas, com o nome do cliente");
printjson(db.contas_receber.aggregate([
  { $match: { status: "pago" } },
  { $lookup: { from: "clientes", localField: "cliente_id", foreignField: "_id", as: "cliente" } },
  { $unwind: "$cliente" },
  { $project: { _id: 0, cliente: "$cliente.nome", data_vencimento: 1, valor_receber: 1 } }
]).toArray());

// ---------- 9. Contas a pagar em ABERTO, agrupadas por data de vencimento ----------
// O enunciado pede "data e valor de pagamento", mas uma conta em aberto ainda não tem objeto de pagamento (ele só
// é criado quando a conta é paga). Por isso se mostra a data de VENCIMENTO e o valor A PAGAR de cada grupo.
print("9) contas a pagar em aberto, agrupadas por data de vencimento");
printjson(db.contas_pagar.aggregate([
  { $match: { status: "aberto" } },
  { $group: { _id: "$data_vencimento", quantidade: { $sum: 1 }, valor_total: { $sum: "$valor_pagar" } } },
  { $sort: { _id: 1 } }
]).toArray());

// ---------- 10. Cidade e quantidade de clientes daquela cidade ----------
print("10) clientes por cidade");
printjson(db.clientes.aggregate([
  { $group: { _id: "$endereco.cidade", quantidade: { $sum: 1 } } },
  { $sort: { _id: 1 } }
]).toArray());
