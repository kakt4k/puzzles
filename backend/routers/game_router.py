import uuid

import jwt
from fastapi import APIRouter
from fastapi.params import Depends
from fastapi.websockets import WebSocket, WebSocketDisconnect

from dto.auth_dto import UserSchema
from dto.dto import ReturnDetail
from dto.game_dto import AddRoomSchema
from security.security import verify_token

game_router = APIRouter(tags=["Ws"])

connections = {}

rooms = []


@game_router.get("/api/rooms")
async def get_rooms():
    # return rooms
    print(len(rooms))
    free_rooms = []
    for item in rooms:
        if item['free']:
            free_rooms.append({'id': item['id'], 'name': item['name'], 'image': item['image'], 'time': item['time'], })
    return free_rooms


@game_router.websocket('/ws/room')
async def room_ws(websocket: WebSocket):
    try:
        await websocket.accept()
        token = websocket.headers['token']
        token = jwt.decode(token, "secret", algorithms=["HS256"])
        connections[token['id']] = websocket
    except:
        await websocket.send_json({"error": "Invalid token"})
        await websocket.close()
    while True:
        data = await websocket.receive_json()
        id = uuid.uuid4().hex
        await  websocket.send_json({"event": "you_create", "id": id})
        rooms.append({'user_id': token['id'], 'name': data['name'], 'id': id, 'time': data['time'],
                      'image': data['image'], 'free': True, 'first': None, 'second': None})
        print(rooms[0]['free'])
        for user_id in connections.keys():
            try:
                free_rooms = []
                for item in rooms:
                    if item['free']:
                        free_rooms.append(
                            {'id': item['id'], 'name': item['name'], 'image': item['image'], 'time': item['time'], })
                await connections[user_id].send_json({
                    'event': 'new_room',
                    'rooms': free_rooms
                })
            except:
                await connections[user_id].close()


@game_router.websocket("/ws/room/{id}")
async def room_ws_id(websocket: WebSocket, id: str):
    try:
        await websocket.accept()
        token = websocket.headers['token']
        token = jwt.decode(token, "secret", algorithms=["HS256"])
    except:
        print('ДИЗКОНЕКТ')
        await websocket.send_json({"error": "Invalid token"})
        await websocket.close()
    have_room = False
    index = -1
    for i in range(len(rooms)):
        if rooms[i]['id'] == id and rooms[i]['free']:
            index = i
            if rooms[i]['first'] is None:
                rooms[i]['first'] = websocket
            else:
                rooms[i]['second'] = websocket
                rooms[i]['free'] = False
                await websocket.send_json({"event": 'ready', 'room': {
                    'name': rooms[i]['name'], 'time': rooms[i]['time'], 'image': rooms[i]['image'],
                }})
                await rooms[i]['first'].send_json({"event": 'ready', 'room': {
                    'name': rooms[i]['name'], 'time': rooms[i]['time'], 'image': rooms[i]['image'],
                }})
            have_room = True
            break
    if not have_room:
        print('ДИЗКОНЕКТ')
        return {'error': 'Нет комнаты с таким id'}
    print(len(rooms), index)
    while True:
        data = await websocket.receive_json()
        if rooms[index]['first'] == websocket:
            rooms[index]['first_score'] = data['score']
            rooms[index]['first_left_time'] = data['left_time']
            if 'second_score' in rooms[index]:
                await  rooms[index]['second'].send_json(
                    {"event": 'end', 'score': data['score'], 'left_time': data['left_time'], })
                await websocket.send_json(
                    {"event": 'end', 'score': rooms[index]['second_score'],
                     'left_time': rooms[index]['second_left_time']})
                rooms.pop(index)
        else:
            rooms[index]['second_score'] = data['score']
            rooms[index]['second_left_time'] = data['left_time']
            if 'first_score' in rooms[index]:
                await rooms[index]['first'].send_json(
                    {"event": 'end', 'score': data['score'], 'left_time': data['left_time'], })
                await websocket.send_json(
                    {"event": 'end', 'score': rooms[index]['first_score'],
                     'left_time': rooms[index]['first_left_time']})
                rooms.pop(index)
