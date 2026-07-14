from fastapi import FastAPI, Query, HTTPException
from pydantic import BaseModel
from typing import Optional
import os
from dotenv import load_dotenv
import logging

# Load environment variables
load_dotenv()

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

# Initialize FastAPI app
app = FastAPI(
    title="Katonic Test API",
    description="Simple REST API for testing Katonic AppStudio deployment",
    version="1.0.0"
)

# Configuration from environment variables
class Config:
    API_NAME = os.getenv("API_NAME", "Katonic Test API")
    API_VERSION = os.getenv("API_VERSION", "1.0.0")
    ENVIRONMENT = os.getenv("ENVIRONMENT", "development")
    DEBUG_MODE = os.getenv("DEBUG_MODE", "false").lower() == "true"
    MAX_ITEMS = int(os.getenv("MAX_ITEMS", "100"))
    TIMEOUT = int(os.getenv("TIMEOUT", "30"))

# Request/Response Models
class Item(BaseModel):
    id: int
    name: str
    description: Optional[str] = None
    price: float
    quantity: int

class HealthResponse(BaseModel):
    status: str
    api_name: str
    environment: str
    version: str

class ProcessResponse(BaseModel):
    input: str
    processed: str
    parameters: dict

# Sample data
items_db = [
    {"id": 1, "name": "Laptop", "description": "High-performance laptop", "price": 999.99, "quantity": 5},
    {"id": 2, "name": "Mouse", "description": "Wireless mouse", "price": 29.99, "quantity": 50},
    {"id": 3, "name": "Keyboard", "description": "Mechanical keyboard", "price": 79.99, "quantity": 25},
]

# Routes

@app.get("/", tags=["Root"])
async def root():
    """Root endpoint returning API information"""
    return {
        "message": "Welcome to Katonic Test API",
        "api_name": Config.API_NAME,
        "version": Config.API_VERSION,
        "docs_url": "/docs",
        "endpoints": {
            "health": "/health",
            "items": "/items",
            "process": "/process"
        }
    }

@app.get("/health", response_model=HealthResponse, tags=["Health"])
async def health_check():
    """Health check endpoint"""
    logger.info(f"Health check from {Config.ENVIRONMENT} environment")
    return {
        "status": "healthy",
        "api_name": Config.API_NAME,
        "environment": Config.ENVIRONMENT,
        "version": Config.API_VERSION
    }

@app.get("/items", response_model=list[Item], tags=["Items"])
async def list_items(
    skip: int = Query(0, ge=0),
    limit: int = Query(10, ge=1, le=Config.MAX_ITEMS)
):
    """
    List items with pagination
    
    - **skip**: Number of items to skip (default: 0)
    - **limit**: Number of items to return (default: 10, max: {})
    """.format(Config.MAX_ITEMS)
    
    logger.info(f"Listing items - skip: {skip}, limit: {limit}")
    return items_db[skip:skip + limit]

@app.get("/items/{item_id}", response_model=Item, tags=["Items"])
async def get_item(item_id: int):
    """Get a specific item by ID"""
    logger.info(f"Fetching item with ID: {item_id}")
    
    for item in items_db:
        if item["id"] == item_id:
            return item
    
    raise HTTPException(status_code=404, detail=f"Item {item_id} not found")

@app.post("/items", response_model=Item, tags=["Items"])
async def create_item(item: Item):
    """Create a new item"""
    logger.info(f"Creating new item: {item.name}")
    
    # Check if ID already exists
    if any(i["id"] == item.id for i in items_db):
        raise HTTPException(status_code=400, detail="Item ID already exists")
    
    item_dict = item.model_dump()
    items_db.append(item_dict)
    return item_dict

@app.post("/process", response_model=ProcessResponse, tags=["Processing"])
async def process_data(
    text: str = Query(..., min_length=1, max_length=500),
    uppercase: bool = Query(False),
    reverse: bool = Query(False),
    repeat: int = Query(1, ge=1, le=5)
):
    """
    Process text with configurable parameters
    
    - **text**: Input text to process
    - **uppercase**: Convert to uppercase (default: false)
    - **reverse**: Reverse the text (default: false)
    - **repeat**: Number of times to repeat (default: 1, max: 5)
    """
    
    logger.info(f"Processing text with params - uppercase: {uppercase}, reverse: {reverse}, repeat: {repeat}")
    
    processed = text
    
    if uppercase:
        processed = processed.upper()
    
    if reverse:
        processed = processed[::-1]
    
    processed = (processed + " ") * repeat
    processed = processed.strip()
    
    return {
        "input": text,
        "processed": processed,
        "parameters": {
            "uppercase": uppercase,
            "reverse": reverse,
            "repeat": repeat,
            "api_version": Config.API_VERSION,
            "environment": Config.ENVIRONMENT,
            "debug_mode": Config.DEBUG_MODE
        }
    }

@app.get("/config", tags=["Configuration"])
async def get_config():
    """Get current configuration (useful for debugging)"""
    logger.info("Config requested")
    
    if not Config.DEBUG_MODE:
        raise HTTPException(status_code=403, detail="Debug mode not enabled")
    
    return {
        "api_name": Config.API_NAME,
        "api_version": Config.API_VERSION,
        "environment": Config.ENVIRONMENT,
        "debug_mode": Config.DEBUG_MODE,
        "max_items": Config.MAX_ITEMS,
        "timeout": Config.TIMEOUT
    }

if __name__ == "__main__":
    import uvicorn
    port = int(os.getenv("PORT", "8000"))
    uvicorn.run(app, host="0.0.0.0", port=port)
