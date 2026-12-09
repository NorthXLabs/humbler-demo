import assert from 'node:assert/strict';
import { test } from 'node:test';
import { createUploadHandler } from '../app/intake.js';

async function writesForUpload(size) {
  const writes = [];
  const handler = createUploadHandler(async (record) => {
    writes.push(record);
  });

  await handler({
    Records: [{
      s3: {
        bucket: { name: 'sample-uploads' },
        object: { key: 'incoming/hello+world.txt', size },
      },
    }],
  });

  return writes;
}

test('records one write for a nonempty upload', async () => {
  assert.deepEqual(await writesForUpload(12), [
    { bucket: 'sample-uploads', key: 'incoming/hello world.txt', size: 12 },
  ]);
});

test('skips the write for an empty upload', async () => {
  assert.deepEqual(await writesForUpload(0), []);
});
