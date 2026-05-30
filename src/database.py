
from sqlalchemy import create_engine

def get_engine(path='sqlite:///data/warehouse/arbitrage.db'):
    return create_engine(path)
