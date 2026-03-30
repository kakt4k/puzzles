from pydantic import BaseModel

class AddRoomSchema(BaseModel):
    name: str