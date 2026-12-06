const { ethers } = require("hardhat");

async function main() {
  const Voting = await ethers.getContractFactory("Voting");
  const voting = await Voting.deploy();
  await voting.waitForDeployment();
  console.log("Voting contract deployed to:", await voting.getAddress());
  console.log("Save this address for the next integration step.");
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
