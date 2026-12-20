var u = require("util");
function fib(n) { if (n < 2) return n; return fib(n-1) + fib(n-2); }
console.log("fib(7) =", fib(7));
var a = [1, 2, 3];
a.push(4);
for (var i = 0; i < a.length; i++) { a[i] = u.square(a[i]); }
console.log(a.join(","), u.name);
var o = {x: 1}; o.x += 5; o["y"] = "z";
console.log(o.x + o.y, typeof o, "abc".toUpperCase());
