-- Exercício 1:
use exercicio_operadores


db.usuarios.insertMany([
  { nome: "Ana", idade: 22, cidade: "Nova Serrana", ativo: true },
  { nome: "Carlos", idade: 30, cidade: "Nova Serrana", ativo: false },
  { nome: "Mariana", idade: 25, cidade: "Belo Horizonte", ativo: true },
  { nome: "João", idade: 28, cidade: "São Paulo", ativo: true },
  { nome: "Fernanda", idade: 35, cidade: "Rio de Janeiro", ativo: false }
])

-- Exercício 2:
db.usuarios.find({ idade: { $gte: 18 }, ativo: true })

-- Exercício 3:
db.usuarios.find({ $or: [ { cidade: "Nova Serrana" }, { idade: { $lt: 25 } } ] })

-- Exercício 4:
db.usuarios.find({ ativo: false })

-- Exercício 5:
db.usuarios.find({ $and: [ { cidade: { $ne: "Nova Serrana" } }, { idade: { $lte: 40 } } ] })

-- Exercício 6A:
db.usuarios.find({ idade: { $gte: 30, $lte: 50 } })

-- Exercício 6B:
db.usuarios.find({ cidade: { $ne: "Nova Serrana" }, ativo: true })
