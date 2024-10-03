import { createClient } from 'redis';

export const handler = async (event, context) => {
  context.callbackWaitsForEmptyEventLoop = false

  const event_length = Object.keys(event).length

  console.log("event values are: " + event);
  console.log("event_length is: " + event_length);

  const client = createClient({
    url: 'redis://localhost.localstack.cloud:4510'
  });

  client.on('error', err => console.log('Redis Client Error', err));
  console.log("Connecting to redis...");
  await client.connect();
  console.log("Connected to redis");

  let value;

  if (event_length > 0) {
    if ('set' in event && event.set != '') {
      console.log('Setting redis key ' + event.set.key + ':' + event.set.value)
      await client.set(event.set.key, event.set.value);
    }
    else if ('get' in event && event.get != '') {
      console.log('Retrieving redis key value for ' + event.get)
      value = await client.get(event.get);
    }
    else if ('del' in event && event.del != '') {
      console.log('Deleting key ' + event.del)
      value = await client.del(event.del);
    }
  } else {
    console.log("event is empty")
  }

  await client.disconnect();
  console.log(value);

  // TODO implement
  const response = {
    statusCode: 200,
    body: JSON.stringify('Hello from Lambda!'),
  };

  return response;
};

