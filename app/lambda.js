import { DynamoDBClient, PutItemCommand } from '@aws-sdk/client-dynamodb';
import { createUploadHandler } from './intake.js';

const client = new DynamoDBClient();

export const handler = createUploadHandler(({ bucket, key, size }) => {
  return client.send(new PutItemCommand({
    TableName: process.env.UPLOADS_TABLE,
    Item: {
      object_id: { S: `${bucket}/${key}` },
      bucket: { S: bucket },
      object_key: { S: key },
      size_bytes: { N: String(size) },
    },
  }));
});
