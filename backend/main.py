import asyncio

import jwt
import uvicorn
from fastapi import FastAPI, Depends, HTTPException
from starlette.middleware.cors import CORSMiddleware
from starlette.websockets import WebSocket, WebSocketDisconnect

from db.model import setup_database
from routers.auth_router import auth_router
from routers.game_router import game_router
from security.security import verify_token

app = FastAPI()
app.include_router(auth_router)
app.include_router(game_router)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)
connections = {}


# @app.websocket("/ws/{id}")
# async def websocket_endpoint(websocket: WebSocket, id: int):
#     token = websocket.headers['token']
#     token = jwt.decode(token, "secret", algorithms=["HS256"])
#     await websocket.accept()
#     connections[token['id']] = websocket
#     print(connections)
#     try:
#         while True:
#             data = await websocket.receive_text()
#             await connections[id].send_text(data)
#     except WebSocketDisconnect:
#         await connections[token['id']].close()
#         connections.pop(token['id'])

if __name__ == '__main__':
    asyncio.run(setup_database())
    uvicorn.run('main:app', host="0.0.0.0", reload=True, port=8000)