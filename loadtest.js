import http from 'k6/http';
import { check } from 'k6';


export let options = {
  stages: [
    { duration: '30s', target: 50 },  // Ramp up to 50 users in 30 seconds
    { duration: '1m', target: 100 },  // Stay at 100 users for 1 minute
    { duration: '5m', target: 500 },  // Stay at 500 users for 5 minutes
    { duration: '2m', target: 0 },    // Ramp down to 0 users in 2 minutes
  ],
};

export default function () {
  const res = http.get(process.env.ENDPOINT_URL);
  check(res, {
    'is status 200': (r) => r.status === 200,
  });
}
