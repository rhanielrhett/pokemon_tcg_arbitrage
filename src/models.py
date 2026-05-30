
from dataclasses import dataclass

@dataclass
class Card:
    card_id:str
    card_name:str
    set_name:str
    cost_basis:float
