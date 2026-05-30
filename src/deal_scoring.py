
def deal_quality_score(expected_roi, liquidity, holding_months):
    return (expected_roi * liquidity) / max(holding_months,1)
