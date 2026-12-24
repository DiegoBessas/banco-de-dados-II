// Aula 06 - Operadores lógicos ($and, $or, $not, $nor) combinados com os de comparação
// Exercícios dos slides "BD2 - NoSql.pdf" (banco exercicio_operadores, coleção usuarios).
//
// COMO EXECUTAR:  mongosh --file exercicios-operadores.js
//
// CORREÇÕES em relação a resolucao-original/exercicios_operadores_diego.js (e .txt):
//   * os comentários começavam com "--" (comentário do SQL), que não é comentário em JavaScript: o arquivo
//     não executava. Aqui os comentários usam "//";
//   * "use exercicio_operadores" só funciona digitado no mongosh; dentro de um arquivo se escreve use('...');
//   * o exercício 6 é UMA consulta com as três condições (idade entre 30 e 50 E fora de Nova Serrana E ativo).
//     O original separava em 6A e 6B, que respondem a perguntas diferentes (ver o README).
// O exercício 5 do original (cidade diferente de Nova Serrana E idade <= 40) já estava correto.

use('exercicio_operadores');
db.dropDatabase();
use('exercicio_operadores');

// Exercício 1: 5 usuários, todos maiores de 18 anos, pelo menos 2 de Nova Serrana
db.usuarios.insertMany([
  { nome: "Ana",      idade: 22, cidade: "Nova Serrana",   ativo: true },
  { nome: "Carlos",   idade: 30, cidade: "Nova Serrana",   ativo: false },
  { nome: "Mariana",  idade: 25, cidade: "Belo Horizonte", ativo: true },
  { nome: "João",     idade: 28, cidade: "São Paulo",      ativo: true },
  { nome: "Fernanda", idade: 35, cidade: "Rio de Janeiro", ativo: false }
]);

const nomes = (docs) => docs.map(d => d.nome).join(" | ") || "(nenhum)";

// Exercício 2: idade >= 18 e ativos
print("2)", nomes(db.usuarios.find({ idade: { $gte: 18 }, ativo: true }).toArray()));

// Exercício 3: moram em Nova Serrana OU têm menos de 25 anos
print("3)", nomes(db.usuarios.find({ $or: [ { cidade: "Nova Serrana" }, { idade: { $lt: 25 } } ] }).toArray()));

// Exercício 4: não estão ativos
print("4)", nomes(db.usuarios.find({ ativo: false }).toArray()));

// Exercício 5: não moram em Nova Serrana NEM têm mais de 40 anos (= cidade != NS E idade <= 40)
print("5)", nomes(db.usuarios.find({ $and: [ { cidade: { $ne: "Nova Serrana" } }, { idade: { $lte: 40 } } ] }).toArray()));

// Exercício 6: idade entre 30 e 50, E moram fora de Nova Serrana, E estão ativos (uma só consulta)
print("6)", nomes(db.usuarios.find({ idade: { $gte: 30, $lte: 50 }, cidade: { $ne: "Nova Serrana" }, ativo: true }).toArray()));

// As duas metades do exercício 6, separadas (o que o original fazia), para comparar:
print("6a) só idade entre 30 e 50:", nomes(db.usuarios.find({ idade: { $gte: 30, $lte: 50 } }).toArray()));
print("6b) só fora de NS e ativos:", nomes(db.usuarios.find({ cidade: { $ne: "Nova Serrana" }, ativo: true }).toArray()));
