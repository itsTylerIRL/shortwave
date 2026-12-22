'use strict';
new BroadcastChannel('shortwave').postMessage('signed-in');
setTimeout(() => window.close(), 600);
