export function createUploadHandler(writeRecord) {
  return async function handleUpload(event) {
    console.log(event);

    for (const { s3 } of event.Records) {
      const bucket = s3.bucket.name;
      const object = s3.object;
      const key = decodeURIComponent(object.key.replace(/\+/g, ' '));
      await writeRecord({ bucket, key, size: object.size });
    }
  };
}
