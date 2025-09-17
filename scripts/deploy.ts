import { network } from "hardhat";

const { ethers } = await network.connect({
  network: "hardhatOp",
  chainType: "op",
});


async function main() {
  // Get the contract factory (like a blueprint)
  const MyContract = await ethers.getContractFactory("Voting");

  // Deploy the contract (this sends a tx to the blockchain)
  const myContract = await MyContract.deploy();

  // Wait for it to be mined
  await myContract.waitForDeployment();

  console.log("MyContract deployed to:", await myContract.getAddress());
}

// Boilerplate to handle errors
main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
