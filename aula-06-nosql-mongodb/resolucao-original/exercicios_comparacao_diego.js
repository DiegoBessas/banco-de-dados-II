//Exercício 1:

db.produtos.insertMany([
  {
    nome: "Teclado Mecânico",
    preco: 250,
    categoria: ["perifericos", "gaming", "hardware"],
    estoque: 15
  },
  {
    nome: "Mouse Óptico",
    preco: 80,
    categoria: ["perifericos", "acessorios", "hardware"],
    estoque: 8
  },
  {
    nome: "Monitor Full HD",
    preco: 600,
    categoria: ["video", "hardware", "perifericos"],
    estoque: 20
  },
  {
    nome: "Cadeira Gamer",
    preco: 150,
    categoria: ["mobilia", "gaming", "conforto"],
    estoque: 5
  },
  {
    nome: "Headset",
    preco: 120,
    categoria: ["audio", "gaming", "perifericos"],
    estoque: 12
  }
])

//Exercício 2:
db.produtos.find({ preco: { $gt: 50 } })

//Exercício 3:
db.produtos.find({ estoque: { $lte: 10 } })

//Exercício 4:
db.produtos.find({ categoria: { $nin: ["perifericos"] } })

//Exercício 5:
db.produtos.find({ preco: { $gte: 50, $lte: 200 } })

//Exercício 6:
db.produtos.find({ preco: { $eq: 150 } })

