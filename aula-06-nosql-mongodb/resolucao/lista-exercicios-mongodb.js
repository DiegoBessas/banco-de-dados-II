// Aula 06 - Lista de exercícios de MongoDB: insertOne, insertMany, find, deleteOne, deleteMany e drop (coleção alunos)
// As respostas são as que estavam no arquivo da lista (resolucao-original/lista-exercicios-mongodb-com-respostas.docx),
// copiadas sem mudança de lógica e reunidas em um script que executa do começo ao fim.
//
// COMO EXECUTAR:  mongosh --file lista-exercicios-mongodb.js
//
// O que foi acrescentado: a seleção/limpeza do banco no início, o printjson(...toArray()) para mostrar os
// resultados quando o arquivo é executado, e um resumo de quantos documentos cada comando afetou.

use('lista_exercicios_mongodb');
db.dropDatabase();
use('lista_exercicios_mongodb');

const mostrar = (titulo, docs) => print(titulo + " -> " + docs.length + " documento(s): " + JSON.stringify(docs));

// ---- insertOne ----
// Exercício 1
db.alunos.insertOne({ nome: "João Pedro", idade: 19, curso: "Informática", cidade: "Uberaba" });
// Exercício 2
db.alunos.insertOne({ nome: "Mariana Alves", idade: 22, curso: "Enfermagem", ativo: true });
// Exercício 3
db.alunos.insertOne({ nome: "Rafael Souza", idade: 25, curso: "Administração", telefone: "34 99999-8888" });
// Exercício 4
db.alunos.insertOne({ nome: "Fernanda Lima", idade: 18, curso: "Engenharia Civil", cidade: "Uberlândia", ativo: true, mensalidade: 950.50 });

// ---- insertMany ----
// Exercício 5
db.alunos.insertMany([
  { nome: "Lucas Martins" },
  { nome: "Carla Mendes" },
  { nome: "Bruno Henrique" },
  { nome: "Patrícia Gomes" }
]);
// Exercício 6
db.alunos.insertMany([
  { nome: "Ana Silva",     idade: 20, curso: "Design Gráfico", cidade: "Uberaba" },
  { nome: "Pedro Lima",    idade: 22, curso: "Design Gráfico", cidade: "Uberlândia" },
  { nome: "Clara Souza",   idade: 19, curso: "Design Gráfico", cidade: "Belo Horizonte" },
  { nome: "Felipe Alves",  idade: 21, curso: "Design Gráfico", cidade: "Uberaba" },
  { nome: "Juliana Costa", idade: 23, curso: "Design Gráfico", cidade: "Uberlândia" }
]);
// Exercício 7
db.alunos.insertMany([
  { nome: "Carlos Silva",  curso: "Direito",     ativo: true },
  { nome: "Beatriz Souza", curso: "Medicina",    ativo: true },
  { nome: "Ricardo Lima",  curso: "Engenharia",  ativo: true }
]);
print("Total de alunos inseridos: " + db.alunos.countDocuments({}));

// ---- find ----
// Exercício 8
mostrar("8) todos", db.alunos.find().toArray());
// Exercício 9
mostrar("9) curso Medicina", db.alunos.find({ curso: "Medicina" }).toArray());
// Exercício 10
mostrar("10) idade > 20", db.alunos.find({ idade: { $gt: 20 } }).toArray());
// Exercício 11
mostrar("11) cidade Uberaba", db.alunos.find({ cidade: "Uberaba" }).toArray());
// Exercício 12 (projeção: só nome e curso, sem o _id)
mostrar("12) nome e curso", db.alunos.find({}, { nome: 1, curso: 1, _id: 0 }).toArray());
// Exercício 13
mostrar("13) ativo = true", db.alunos.find({ ativo: true }).toArray());
// Exercício 14
mostrar("14) Engenharia Civil com menos de 25", db.alunos.find({ curso: "Engenharia Civil", idade: { $lt: 25 } }).toArray());
// Exercício 15
mostrar("15) Fernanda Lima", db.alunos.find({ nome: "Fernanda Lima" }).toArray());

// ---- deleteOne / deleteMany / drop ----
// Exercício 16
print("16) deleteOne João Pedro -> apagados: " + db.alunos.deleteOne({ nome: "João Pedro" }).deletedCount);
// Exercício 17
print("17) deleteOne curso Direito -> apagados: " + db.alunos.deleteOne({ curso: "Direito" }).deletedCount);
// Exercício 18
print("18) deleteMany Design Gráfico -> apagados: " + db.alunos.deleteMany({ curso: "Design Gráfico" }).deletedCount);
// Exercício 19 (a Fernanda tem exatamente 18 anos: $lt 18 não a inclui, então nada é apagado)
print("19) deleteMany idade < 18 -> apagados: " + db.alunos.deleteMany({ idade: { $lt: 18 } }).deletedCount);
print("Restaram " + db.alunos.countDocuments({}) + " alunos.");

// Exercício 20
db.temporarios.insertMany([
  { nome: "Teste 1" },
  { nome: "Teste 2" }
]);
print("20) temporarios antes do drop: " + db.temporarios.countDocuments({}));
db.temporarios.drop();
print("20) temporarios depois do drop: " + db.temporarios.countDocuments({}));
