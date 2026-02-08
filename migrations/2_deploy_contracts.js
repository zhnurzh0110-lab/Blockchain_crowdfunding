const RewardToken = artifacts.require("RewardToken");
const Crowdfunding = artifacts.require("Crowdfunding");

module.exports = async function (deployer, network, accounts) {
  // Deploy RewardToken
  await deployer.deploy(RewardToken);
  const rewardToken = await RewardToken.deployed();
  console.log("RewardToken deployed to:", rewardToken.address);

  // Deploy Crowdfunding with token address
  await deployer.deploy(Crowdfunding, rewardToken.address);
  const crowdfunding = await Crowdfunding.deployed();
  console.log("Crowdfunding deployed to:", crowdfunding.address);

  // Transfer ownership to Crowdfunding so it can mint
  await rewardToken.transferOwnership(crowdfunding.address);
  console.log("RewardToken ownership transferred to Crowdfunding");
};
