from fastapi import APIRouter, HTTPException
from fastapi.params import Depends
from sqlalchemy import select

from db.model import SessionDep, UserModel
from dto.auth_dto import EntranceSchema, TokenSchema, RegisterSchema, UserSchema
import bcrypt
import jwt

from security.security import verify_token

auth_router = APIRouter(prefix="/api/auth", tags=["Auth"])

@auth_router.post("/entrance", summary="Вход")
async def entrance(body: EntranceSchema, session: SessionDep) -> TokenSchema:
    query = select(UserModel).filter(UserModel.username == body.username)
    user = await session.execute(query)
    user = user.scalar_one_or_none();
    if not user or not bcrypt.checkpw(body.password.encode(), user.password):
        raise HTTPException(status_code=404, detail="Неверный username или пароль")
    token = jwt.encode({"id": user.id}, "secret", algorithm="HS256")
    return {"token": token}

@auth_router.post("/register", summary="Регистрация")
async def register(body: RegisterSchema, session: SessionDep) -> TokenSchema:
    query = select(UserModel).filter(UserModel.username == body.username)
    old_user = await session.execute(query)
    old_user =old_user.scalar_one_or_none()
    if old_user:
        raise HTTPException(status_code=409, detail="Такой username уже занят")
    password = bcrypt.hashpw(body.password.encode(), bcrypt.gensalt())
    user = UserModel(name=body.name, surname=body.surname, username=body.username, password=password)
    session.add(user)
    await session.commit()
    user.id
    token = jwt.encode({"id": user.id}, "secret", algorithm="HS256")
    return {"token": token}

@auth_router.get('/me', summary="Информация о текущем пользователе")
async def me(session: SessionDep, token=Depends(verify_token)) -> UserSchema:
    query = select(UserModel).filter(UserModel.id == token["id"])
    user = await session.execute(query)
    user = user.scalar()
    return {"username": user.username, "name": user.name, "surname": user.surname}

