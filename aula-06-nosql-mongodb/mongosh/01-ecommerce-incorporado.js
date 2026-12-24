// Aula 06 - Banco de um E-Commerce de supermercado com relacionamento INCORPORADO (embedded)
// GABARITO DE REFERÊNCIA feito para este repositório (não é um arquivo entregue pelo Diego): serve de modelo
// para o exercício "Desenvolvendo um banco para um sistema de E-Commerce" dos slides.
//
// COMO EXECUTAR:  mongosh --file 01-ecommerce-incorporado.js
//
// Decisões:
//  * Como o enunciado pede o modelo incorporado, o pedido guarda uma CÓPIA dos dados do cliente e dos itens
//    (nome, descrição, preço e categoria do produto no momento da compra): se o preço mudar depois, o pedido
//    antigo continua mostrando o preço que foi cobrado.
//  * Datas como texto no formato AAAA-MM-DD, igual aos slides (assim ordenam corretamente como texto).
//  * O campo "senha" segue a estrutura do enunciado, mas aqui só há textos de demonstração. Em um sistema real
//    NUNCA se guarda a senha em texto puro: guarda-se o hash (bcrypt ou argon2).

// 1. Criar o banco de dados (apaga o anterior para o script poder ser repetido)
use('ecommerce');
db.dropDatabase();
use('ecommerce');

// 2 e 3. Cinco clientes, com e-mails e cidades diferentes
db.clientes.insertMany([
  { nome: "João da Silva", email: "joao@exemplo.com",   senha: "senha_demo_1", telefone: "37999990001",
    endereco: { rua: "Rua A", numero: 123, cidade: "Nova Serrana",  estado: "MG", cep: "35519-000" } },
  { nome: "Maria Oliveira", email: "maria@exemplo.com", senha: "senha_demo_2", telefone: "37999990002",
    endereco: { rua: "Rua B", numero: 45,  cidade: "Divinópolis",   estado: "MG", cep: "35500-000" } },
  { nome: "Carlos Pereira", email: "carlos@exemplo.com", senha: "senha_demo_3", telefone: "31999990003",
    endereco: { rua: "Av. Central", numero: 800, cidade: "Belo Horizonte", estado: "MG", cep: "30110-000" } },
  { nome: "Ana Souza", email: "ana@exemplo.com",       senha: "senha_demo_4", telefone: "37999990004",
    endereco: { rua: "Rua C", numero: 9,   cidade: "Pará de Minas", estado: "MG", cep: "35660-000" } },
  { nome: "Pedro Lima", email: "pedro@exemplo.com",    senha: "senha_demo_5", telefone: "37999990005",
    endereco: { rua: "Rua D", numero: 310, cidade: "Pitangui",      estado: "MG", cep: "35650-000" } }
]);

// 4 e 5. Dez produtos, de categorias diferentes, estoque 10 cada
db.produtos.insertMany([
  { nome: "Arroz",          descricao: "Arroz integral tipo 1",     preco: 39.00, categoria: "Alimentício", estoque: 10 },
  { nome: "Feijão",         descricao: "Feijão carioquinha tipo 1", preco: 19.00, categoria: "Alimentício", estoque: 10 },
  { nome: "Leite",          descricao: "Leite integral 1L",         preco: 5.50,  categoria: "Laticínios",  estoque: 10 },
  { nome: "Sabão em pó",    descricao: "Sabão em pó 1kg",           preco: 14.90, categoria: "Limpeza",     estoque: 10 },
  { nome: "Shampoo",        descricao: "Shampoo hidratante 350ml",  preco: 17.80, categoria: "Higiene",     estoque: 10 },
  { nome: "Refrigerante",   descricao: "Refrigerante cola 2L",      preco: 9.90,  categoria: "Bebidas",     estoque: 10 },
  { nome: "Pão de forma",   descricao: "Pão de forma tradicional",  preco: 8.50,  categoria: "Padaria",     estoque: 10 },
  { nome: "Banana",         descricao: "Banana prata (kg)",         preco: 6.90,  categoria: "Hortifrúti",  estoque: 10 },
  { nome: "Carne moída",    descricao: "Carne bovina moída (kg)",   preco: 36.00, categoria: "Açougue",     estoque: 10 },
  { nome: "Ração para cães", descricao: "Ração adulto 1kg",         preco: 22.00, categoria: "Pet",         estoque: 10 }
]);

// Monta um item do pedido copiando os dados do produto e acrescentando a quantidade
function item(nomeProduto, quantidade) {
  const p = db.produtos.findOne({ nome: nomeProduto });
  return { nome: p.nome, descricao: p.descricao, preco: p.preco, categoria: p.categoria, quantidade: quantidade };
}
// Monta o pedido copiando os dados do cliente (sem a senha!)
function pedido(emailCliente, itens, data) {
  const c = db.clientes.findOne({ email: emailCliente });
  return { cliente: { nome: c.nome, email: c.email, endereco: c.endereco, telefone: c.telefone },
           itens: itens, data_criacao: data, status: "aberto" };
}

// 6 e 7. Três pedidos em aberto, cada um com pelo menos 3 produtos
db.pedidos.insertOne(pedido("joao@exemplo.com",  [item("Arroz", 1), item("Feijão", 2), item("Leite", 6)],              "2025-05-27"));
db.pedidos.insertOne(pedido("maria@exemplo.com", [item("Sabão em pó", 1), item("Shampoo", 2), item("Refrigerante", 3)], "2025-05-28"));
db.pedidos.insertOne(pedido("carlos@exemplo.com",[item("Carne moída", 2), item("Pão de forma", 2), item("Banana", 1), item("Arroz", 1)], "2025-05-29"));

// 8. Fechar o ÚLTIMO pedido inserido: status "fechado" e novo objeto "pagamento" com forma e valor pago
const ultimo = db.pedidos.find().sort({ _id: -1 }).limit(1).toArray()[0];
const valorPedido = ultimo.itens.reduce((soma, i) => soma + i.preco * i.quantidade, 0);
db.pedidos.updateOne(
  { _id: ultimo._id },
  { $set: { status: "fechado", pagamento: { forma_pagamento: "dinheiro", valor_pago: Math.round(valorPedido * 100) / 100 } } }
);

// ---------------- Conferência ----------------
print("--- pedidos (cliente, status, pagamento) ---");
db.pedidos.find({}, { _id: 0, "cliente.nome": 1, status: 1, pagamento: 1 }).sort({ data_criacao: 1 }).toArray()
  .forEach(p => print(JSON.stringify(p)));

// ---------------- Agregações (slides) sobre o pedido fechado ----------------
// Os slides somam "$valor_total", campo que este modelo não tem: aqui o valor do pedido fechado está em
// pagamento.valor_pago. Pedidos abertos não têm pagamento e ficam fora do $match.
print("--- soma e média dos pedidos fechados ---");
printjson(db.pedidos.aggregate([
  { $match: { status: "fechado" } },
  { $group: { _id: null, valor_total_pedidos: { $sum: "$pagamento.valor_pago" }, media_valor: { $avg: "$pagamento.valor_pago" } } }
]).toArray());

print("--- quantidade de pedidos por status ---");
printjson(db.pedidos.aggregate([
  { $group: { _id: "$status", quantidade: { $sum: 1 } } },
  { $sort: { _id: 1 } }
]).toArray());

print("--- total de pedidos ---");
printjson(db.pedidos.aggregate([{ $count: "total_pedidos" }]).toArray());

print("--- clientes por cidade ---");
printjson(db.clientes.aggregate([
  { $group: { _id: "$endereco.cidade", quantidade: { $sum: 1 } } },
  { $sort: { _id: 1 } }
]).toArray());

print("--- pedidos por data, em ordem decrescente (o campo de ordenação é _id.data, que é onde o $group guarda a data) ---");
printjson(db.pedidos.aggregate([
  { $group: { _id: { data: "$data_criacao" }, pedidos: { $sum: 1 } } },
  { $sort: { "_id.data": -1 } }
]).toArray());
