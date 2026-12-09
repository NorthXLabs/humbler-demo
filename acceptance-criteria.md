# Upload handler acceptance criteria

- A nonempty upload produces one record with the bucket, decoded object key and size.
- An empty upload produces no record.
- The handler never logs the full input event.
