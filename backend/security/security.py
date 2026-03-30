import jwt
from fastapi import Depends, HTTPException
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from starlette import status

security = HTTPBearer()

def verify_token(credentials: HTTPAuthorizationCredentials = Depends(security)):
    try:
        token = credentials.credentials
        token = jwt.decode(token, "secret", algorithms=["HS256"])
        return token
    except:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED)