
def classify_card(value):
    if value >= 5000:
        return 'PREMIUM'
    elif value >= 1000:
        return 'MID'
    return 'LOW'
