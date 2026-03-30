from pydantic import BaseModel

class EntranceSchema(BaseModel):
    username: str
    password: str

class TokenSchema(BaseModel):
    token: str

class RegisterSchema(BaseModel):
    username: str
    password: str
    name: str
    surname: str

class UserSchema(BaseModel):
    name: str
    surname: str
    username: str