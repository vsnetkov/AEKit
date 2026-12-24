def add_note(notes: list[str], title: str) -> None:
    if not title.strip():
        raise ValueError("title must not be blank")
    notes.append(title)
