// Run only on the host. Admin credentials never leave the host terminal.
import {RelayClient} from "./client.mjs";
const [command,url="http://127.0.0.1:8080"]=process.argv.slice(2);
const client=new RelayClient(url);
if(command==="create"){
 const secret=process.env.RELAY_ADMIN_SECRET;
 if(!secret)throw Error("Set RELAY_ADMIN_SECRET");
 const result=await client.request("/v1/rooms",secret);
 console.log("Private room invite (share only with consenting participants):",result.invite);
 console.log("Room admin token (keep private):",result.adminToken);
}else if(command==="rotate"||command==="close"){
 const admin=process.env.RELAY_ROOM_ADMIN;
 if(!admin)throw Error("Set RELAY_ROOM_ADMIN");
 console.log(await client.request(command==="rotate"?"/v1/rotate-invite":"/v1/close",admin));
}else{
 console.log("Usage: node room.mjs create|rotate|close [relay URL]");
}
