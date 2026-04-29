const hre = require("hardhat");

async function main() {
  console.log("Deploying ElectionManager contract...");

  const ElectionManager = await hre.ethers.getContractFactory("ElectionManager");
  const election = await ElectionManager.deploy();

  await election.waitForDeployment();

  const address = await election.getAddress();
  console.log("====================================");
  console.log("🎉 Contract deployed successfully!");
  console.log("📌 Address:", address);
  console.log("====================================");
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
