// Aula 06 - Operadores de comparação ($eq, $ne, $gt, $gte, $lt, $lte, $in, $nin)
// Exercícios dos slides "BD2 - NoSql.pdf" (banco exercicios_comparacao, coleção produtos).
//
// COMO EXECUTAR:  mongosh --file exercicios-comparacao.js
//   (ou cole os blocos no mongosh, no MongoDB Compass ou em um playground do VS Code)
//
// CORREÇÕES em relação a resolucao-original/exercicios_comparacao_diego.js:
//   * faltava selecionar o banco: o enunciado manda criar/usar "exercicios_comparacao" (e apagá-lo se já existir);
//   * o exercício 2 pede preço MAIOR QUE 100 e o original usava $gt: 50 (devolvia os 5 produtos, em vez de 4);
//   * os resultados agora são exibidos com printjson(...toArray()), porque em um arquivo executado com
//     "mongosh --file" o resultado de um find() sozinho não é impresso.

use('exercicios_comparacao');
db.dropDatabase();   // "caso já tiver um banco com esse nome, apague-o e crie um novo"
use('exercicios_comparacao');

// Exercício 1: 5 produtos com nome (string), preco (número), categoria (array com 3 categorias) e estoque (número)
db.produtos.insertMany([
  { nome: "Teclado Mecânico", preco: 250, categoria: ["perifericos", "gaming", "hardware"], estoque: 15 },
  { nome: "Mouse Óptico",     preco: 80,  categoria: ["perifericos", "acessorios", "hardware"], estoque: 8 },
  { nome: "Monitor Full HD",  preco: 600, categoria: ["video", "hardware", "perifericos"], estoque: 20 },
  { nome: "Cadeira Gamer",    preco: 150, categoria: ["mobilia", "gaming", "conforto"], estoque: 5 },
  { nome: "Headset",          preco: 120, categoria: ["audio", "gaming", "perifericos"], estoque: 12 }
]);

const nomes = (docs) => docs.map(d => d.nome);

// Exercício 2: preço maior que R$ 100
print("2) preco > 100:", nomes(db.produtos.find({ preco: { $gt: 100 } }).toArray()).join(" | "));

// Exercício 3: estoque menor ou igual a 10
print("3) estoque <= 10:", nomes(db.produtos.find({ estoque: { $lte: 10 } }).toArray()).join(" | "));

// Exercício 4: categoria diferente de "perifericos" (nenhuma das categorias do array pode ser "perifericos")
print("4) sem a categoria perifericos:", nomes(db.produtos.find({ categoria: { $nin: ["perifericos"] } }).toArray()).join(" | "));

// Exercício 5: preço entre 50 e 200, inclusive
print("5) 50 <= preco <= 200:", nomes(db.produtos.find({ preco: { $gte: 50, $lte: 200 } }).toArray()).join(" | "));

// Exercício 6: preço exatamente 150
print("6) preco == 150:", nomes(db.produtos.find({ preco: { $eq: 150 } }).toArray()).join(" | "));
