from typing import Annotated

from fastapi import Depends
from sqlalchemy.ext.asyncio import create_async_engine, async_sessionmaker, AsyncSession
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column

engine = create_async_engine('sqlite+aiosqlite:///db/db.sqlite')

new_session = async_sessionmaker(engine, expire_on_commit=False)


async  def get_session():
    async with new_session() as session:
        yield session

SessionDep = Annotated[AsyncSession, Depends(get_session)]

class Base(DeclarativeBase):
    pass

class UserModel(Base):
    __tablename__ = 'users'
    id: Mapped[int] = mapped_column(autoincrement=True, primary_key=True)
    username: Mapped[str]
    password: Mapped[str]
    name: Mapped[str]
    surname: Mapped[str]


async  def setup_database():
    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.create_all)