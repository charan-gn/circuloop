from __future__ import annotations

import uuid

import pytest
from fastapi.testclient import TestClient

from app import create_app


@pytest.fixture
def client(tmp_path):
    app = create_app(str(tmp_path / "ledger.db"))
    with TestClient(app) as test_client:
        yield test_client


def listing_payload(**overrides):
    payload = {
        "listingId": str(uuid.uuid4()),
        "lotId": str(uuid.uuid4()),
        "material": "ewaste",
        "condition": "reusable",
        "weightKg": 12,
        "note": "Old laptop and charger",
        "lat": "17.385044",
        "lon": "78.486671",
        "ownerId": "generator:33333333-3333-4333-8333-333333333333",
        "actorName": "Asha",
        "ts": 1764000000000,
    }
    payload.update(overrides)
    return payload


def message_payload(listing_id: str, **overrides):
    payload = {
        "messageId": str(uuid.uuid4()),
        "listingId": listing_id,
        "senderId": "collector:44444444-4444-4444-8444-444444444444",
        "senderName": "Ravi",
        "body": "I can pick this up this evening.",
        "ts": 1764000001000,
    }
    payload.update(overrides)
    return payload


def test_create_list_and_get_listing(client):
    payload = listing_payload()
    created = client.post("/listings", json=payload)
    assert created.status_code == 201, created.text
    body = created.json()
    assert body["listingId"] == payload["listingId"]
    assert body["lotId"] == payload["lotId"]
    assert body["material"] == "ewaste"
    assert body["condition"] == "reusable"
    assert body["weightKg"] == 12
    assert body["messageCount"] == 0
    assert body["lastMessageAt"] is None
    assert isinstance(body["createdAt"], int)

    listed = client.get("/listings").json()
    assert [item["listingId"] for item in listed["listings"]] == [payload["listingId"]]
    assert listed["listings"][0]["note"] == "Old laptop and charger"

    fetched = client.get(f"/listings/{payload['listingId']}").json()
    assert fetched == body
    assert client.get(f"/listings/{uuid.uuid4()}").status_code == 404


def test_create_listing_is_idempotent_and_validates(client):
    payload = listing_payload()
    assert client.post("/listings", json=payload).status_code == 201
    replay = client.post("/listings", json=payload)
    assert replay.status_code == 201
    assert len(client.get("/listings").json()["listings"]) == 1

    bad_material = client.post("/listings", json=listing_payload(material="wheat"))
    assert bad_material.status_code == 400
    assert bad_material.json()["error"] == "bad_listing"

    bad_condition = client.post("/listings", json=listing_payload(condition="grade_a"))
    assert bad_condition.status_code == 400

    bad_weight = client.post("/listings", json=listing_payload(weightKg=0))
    assert bad_weight.status_code == 400

    float_weight = client.post("/listings", json=listing_payload(weightKg=1.5))
    assert float_weight.status_code == 400

    bad_latlon = client.post("/listings", json=listing_payload(lat="17.38", lon="78.48"))
    assert bad_latlon.status_code == 400

    missing_lon = client.post("/listings", json=listing_payload(lon=None))
    assert missing_lon.status_code == 400


def test_each_listing_has_its_own_chat_thread(client):
    first = listing_payload(material="pet_plastic", note="Bottles")
    second = listing_payload(material="cardboard", note="Boxes")
    assert client.post("/listings", json=first).status_code == 201
    assert client.post("/listings", json=second).status_code == 201

    first_message = message_payload(first["listingId"], body="I have a van nearby.")
    second_message = message_payload(second["listingId"], body="Can collect tomorrow.")
    response = client.post(
        f"/listings/{first['listingId']}/messages",
        json=first_message,
    )
    assert response.status_code == 201, response.text
    assert response.json()["listingId"] == first["listingId"]
    assert client.post(
        f"/listings/{second['listingId']}/messages",
        json=second_message,
    ).status_code == 201

    first_thread = client.get(f"/listings/{first['listingId']}/messages").json()
    second_thread = client.get(f"/listings/{second['listingId']}/messages").json()
    assert [item["messageId"] for item in first_thread["messages"]] == [
        first_message["messageId"]
    ]
    assert [item["messageId"] for item in second_thread["messages"]] == [
        second_message["messageId"]
    ]
    assert first_thread["messages"][0]["body"] == "I have a van nearby."

    listed = {item["listingId"]: item for item in client.get("/listings").json()["listings"]}
    assert listed[first["listingId"]]["messageCount"] == 1
    assert listed[second["listingId"]]["messageCount"] == 1
    assert listed[first["listingId"]]["lastMessageAt"] is not None

    assert client.get(f"/listings/{uuid.uuid4()}/messages").status_code == 404
    assert client.post(
        f"/listings/{uuid.uuid4()}/messages",
        json=message_payload(str(uuid.uuid4())),
    ).status_code == 404


def test_chat_message_is_idempotent_and_validated(client):
    listing = listing_payload()
    listing_id = listing["listingId"]
    assert client.post("/listings", json=listing).status_code == 201

    message = message_payload(listing_id)
    first = client.post(f"/listings/{listing_id}/messages", json=message)
    second = client.post(f"/listings/{listing_id}/messages", json=message)
    assert first.status_code == 201
    assert second.status_code == 201
    assert first.json() == second.json()
    assert len(client.get(f"/listings/{listing_id}/messages").json()["messages"]) == 1

    empty = client.post(
        f"/listings/{listing_id}/messages",
        json=message_payload(listing_id, body="   "),
    )
    assert empty.status_code == 400
    assert empty.json()["error"] == "bad_message"

    too_long = client.post(
        f"/listings/{listing_id}/messages",
        json=message_payload(listing_id, body="x" * 2001),
    )
    assert too_long.status_code == 400


def test_mesh_feed_and_relay_are_idempotent(client):
    listing = listing_payload()
    listing_id = listing["listingId"]
    message = message_payload(listing_id)
    response = client.post(
        "/mesh/relay",
        json={"listings": [listing], "chats": [message]},
    )
    assert response.status_code == 200, response.text
    body = response.json()
    assert body["acceptedListings"] == [listing_id]
    assert body["acceptedChats"] == [message["messageId"]]
    assert body["rejected"] == []
    assert set(body["accepted"]) == {listing_id, message["messageId"]}

    replay = client.post(
        "/mesh/relay",
        json={"listings": [listing], "chats": [message]},
    ).json()
    assert replay["rejected"] == []
    assert len(client.get("/listings").json()["listings"]) == 1
    assert len(client.get(f"/listings/{listing_id}/messages").json()["messages"]) == 1

    feed = client.get("/mesh/feed", params={"since": 0}).json()
    assert [item["listingId"] for item in feed["listings"]] == [listing_id]
    assert [item["messageId"] for item in feed["chats"]] == [message["messageId"]]
    assert feed["updatedAt"] >= 1

    newer = client.get("/mesh/feed", params={"since": feed["updatedAt"]}).json()
    assert newer["listings"] == []
    assert newer["chats"] == []
    assert newer["updatedAt"] == feed["updatedAt"]


def test_mesh_relay_reports_rejections(client):
    listing = listing_payload()
    bad_chat = message_payload(listing["listingId"])
    response = client.post(
        "/mesh/relay",
        json={
            "listings": [listing, {"listingId": str(uuid.uuid4()), "material": "unknown"}],
            "chats": [bad_chat, {"messageId": str(uuid.uuid4()), "listingId": str(uuid.uuid4()), "body": "hi"}],
        },
    )
    assert response.status_code == 200
    body = response.json()
    assert body["acceptedListings"] == [listing["listingId"]]
    assert body["acceptedChats"] == [bad_chat["messageId"]]
    assert len(body["rejected"]) == 2
    assert {item["kind"] for item in body["rejected"]} == {"listing", "chat"}

    assert client.post("/mesh/relay", json=[]).status_code == 400
    assert client.post(
        "/mesh/relay",
        json={"listings": {}, "chats": []},
    ).status_code == 400
