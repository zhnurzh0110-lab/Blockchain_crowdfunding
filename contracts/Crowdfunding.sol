// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {RewardToken} from "./RewardToken.sol";

contract Crowdfunding {
    struct Campaign {
        string title;
        uint256 goal;
        uint256 deadline;
        uint256 raised;
        address payable owner;
        bool finalized;
    }

    RewardToken public rewardToken;
    uint256 public campaignCount;

    mapping(uint256 => Campaign) public campaigns;
    mapping(uint256 => mapping(address => uint256)) public contributions;

    constructor(address _rewardToken) {
        rewardToken = RewardToken(_rewardToken);
    }

    function createCampaign(
        string memory _title,
        uint256 _goal,
        uint256 _duration
    ) external {
        campaigns[campaignCount++] = Campaign(
            _title,
            _goal,
            block.timestamp + _duration,
            0,
            payable(msg.sender),
            false
        );
    }

    function contribute(uint256 id) external payable {
        Campaign storage c = campaigns[id];
        require(block.timestamp < c.deadline, "Ended");
        require(msg.value > 0, "Zero value");

        c.raised += msg.value;
        contributions[id][msg.sender] += msg.value;

        rewardToken.mint(msg.sender, msg.value * 100);
    }

    function finalizeCampaign(uint256 id) external {
        Campaign storage c = campaigns[id];
        require(block.timestamp >= c.deadline, "Still active");
        require(!c.finalized, "Finalized");

        c.finalized = true;
        c.owner.transfer(c.raised);
    }
}
