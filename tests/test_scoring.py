
from src.deal_scoring import deal_quality_score

def test_score():
    assert deal_quality_score(0.2,10,2) == 1.0
