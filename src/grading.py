
def psa_expected_value(psa10_value, psa9_value, psa10_probability, grading_fee):
    return (psa10_value*psa10_probability + psa9_value*(1-psa10_probability)) - grading_fee
