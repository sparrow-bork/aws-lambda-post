import { createClient } from 'redis';
// const { getDefaultRoleAssumerWithWebIdentity } = require("@aws-sdk/client-sts");
// const { defaultProvider } = require("@aws-sdk/credential-provider-node");

let redisUrl

if (process.env.REDIS_CLUSTER_MODE == 'true') {
  redisUrl = `rediss://${process.env.REDIS_USER}:${process.env.REDIS_PASSWORD}@${process.env.REDIS_HOST}:${process.env.REDIS_PORT}`
} else {
  redisUrl = `redis://${process.env.REDIS_HOST}:${process.env.REDIS_PORT}`
}

console.log(`Connecting to ${redisUrl}`);

const client = createClient({
  url: redisUrl,
  socket: {
    connectTimeout: 1000
  }
});

client.on('error', err => {
  console.log('Redis Client Error', err);
});

client.on('connect', () => {
  console.info('Connected to ElastiCache Redis');
});

await client.connect();

export const handler = async (event, context) => {
  context.callbackWaitsForEmptyEventLoop = false

  const eventLength = Object.keys(event).length

  // // https://www.npmjs.com/package/@aws-sdk/credential-provider-node
  // const provider = defaultProvider({
  //   roleAssumerWithWebIdentity: getDefaultRoleAssumerWithWebIdentity({
  //     region: "us-east-1"
  //   }),
  // });

  // const client = createClient({ redisHost, redisPort });
  let value;

  if (eventLength > 0) {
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

  // // we want to reuse the connection
  // await client.disconnect();
  console.log(value);

  // TODO implement
  const response = {
    statusCode: 200,
    body: JSON.stringify('Hello from Lambda!'),
  };

  return response;
};

