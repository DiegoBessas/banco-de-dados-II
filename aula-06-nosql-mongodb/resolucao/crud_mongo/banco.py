# Conexão com o MongoDB: banco "faculdade", coleção "alunos".
# A string de conexão NÃO fica no código: vem da variável de ambiente MONGO_URL, lida do arquivo .env
# (copie .env.example para .env e preencha; o .env nunca vai para o GitHub, veja o .gitignore).
from dotenv import load_dotenv
from pymongo import MongoClient
import os

load_dotenv()

url = os.getenv("MONGO_URL")

# CORREÇÃO: sem MONGO_URL, o MongoClient(None) conectaria em silêncio em localhost, e o erro só apareceria
# na primeira operação. Aqui o problema é apontado logo, com uma mensagem clara.
if not url:
    raise SystemExit("Defina a variável MONGO_URL (copie .env.example para .env e preencha).")

cliente = MongoClient(url)

db = cliente["faculdade"]
alunos = db["alunos"]
