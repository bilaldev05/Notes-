from fastapi import FastAPI, HTTPException, Body
from fastapi.middleware.cors import CORSMiddleware
from pymongo import MongoClient
from bson import ObjectId

app = FastAPI()

# CORS middleware (required for Flutter web or mobile)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Use specific origins in production
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# MongoDB connection
client = MongoClient("mongodb://localhost:27017")
db = client.notes_app
notes_collection = db.notes

# Helper to convert MongoDB note to JSON serializable
def note_serializer(note):
    return {
        "id": str(note["_id"]),
        "title": note["title"],
        "content": note["content"],
        "timestamp": note["timestamp"]
    }

@app.get("/notes")
def get_notes():
    notes = notes_collection.find()
    return [note_serializer(note) for note in notes]

@app.get("/notes/{note_id}")
def get_note(note_id: str):
    note = notes_collection.find_one({"_id": ObjectId(note_id)})
    if note:
        return note_serializer(note)
    raise HTTPException(status_code=404, detail="Note not found")

@app.post("/notes")
def create_note(note: dict):
    result = notes_collection.insert_one(note)
    return {"id": str(result.inserted_id)}

@app.put("/notes/{note_id}")
def update_note(note_id: str, note_data: dict = Body(...)):
    result = notes_collection.update_one(
        {"_id": ObjectId(note_id)},
        {"$set": {
            "title": note_data["title"],
            "content": note_data["content"],
            "timestamp": note_data["timestamp"]
        }}
    )
    if result.matched_count == 1:
        return {"status": "updated"}
    raise HTTPException(status_code=404, detail="Note not found")

@app.delete("/notes/{note_id}")
def delete_note(note_id: str):
    result = notes_collection.delete_one({"_id": ObjectId(note_id)})
    if result.deleted_count == 1:
        return {"status": "deleted"}
    raise HTTPException(status_code=404, detail="Note not found")


 #python -m uvicorn main:app --reload