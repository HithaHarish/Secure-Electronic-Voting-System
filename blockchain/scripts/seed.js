const hre = require("hardhat");
const wards = require("../data/wards.json");
const candidates = require("../data/candidates.json");
const elections = require("../data/elections.json");

// Helper to parse MongoDB extended JSON formats
function num(x) {
  if (typeof x === "object" && x.$numberInt) return Number(x.$numberInt);
  return Number(x);
}
function oid(x) {
  if (typeof x === "object" && x.$oid) return x.$oid;
  return x;
}

async function main() {
  const [deployer] = await hre.ethers.getSigners();
  const contractAddress = "0x25939CF67e6853039Cb4a2E44D730F0dfE0B4F99";

  const ElectionManager = await hre.ethers.getContractFactory("ElectionManager");
  const contract = ElectionManager.attach(contractAddress);

  console.log("📌 Using contract at:", contractAddress);

  console.log("\n⏳ Uploading wards to blockchain...");

  for (let w of wards) {
    await contract.addWard(
      num(w.ward_number),
      w.ward_name,
      w.district,
      num(w.population),
      w.verifier
    );
    console.log("   ✔ Added ward:", w.ward_name);
  }

  console.log("\n⏳ Uploading candidates to blockchain...");

  for (let c of candidates) {
    await contract.addCandidate(
      c.full_name,
      c.party,
      num(c.ward_number),
      c.phone_number,
      c.aadhar_number,
      c.address
    );
    console.log("   ✔ Added candidate:", c.full_name);
  }

  console.log("\n⏳ Uploading election timing to blockchain...");
  const election = elections[0];

  await contract.setElectionTimes(
    Math.floor(new Date(election.start_time).getTime() / 1000),
    Math.floor(new Date(election.end_time).getTime() / 1000)
  );

  console.log("   ✔ Election timing added!");

  console.log("\n🎉 SEEDING COMPLETE — Blockchain now has:");
  console.log("   → All wards");
  console.log("   → All candidates");
  console.log("   → Election timing");

  console.log("🚀 Frontend can now load everything from blockchain!");
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
