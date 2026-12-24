from dotenv import load_dotenv
from pymongo import MongoClient
import os

load_dotenv()

cliente = MongoClient(
    os.getenv("MONGO_URL")
)

db = cliente["faculdade"]
alunos = db["alunos"]