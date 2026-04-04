# encoder.py

def encode_slot_type(slot):
    mapping = {"morning": 0, "afternoon": 1, "evening": 2, "night": 3}
    return mapping.get(str(slot).lower(), 0)


def encode_work_type_categorical(exposure_score):
    exposure_score = float(exposure_score)
    return 1 if exposure_score > 0.5 else 0


def encode_zone_count(zone_type):

    mapping = {"single": 1, "double": 2, "multiple": 2}

    if isinstance(zone_type, int):
        return zone_type

    return mapping.get(str(zone_type).lower(), 1)
