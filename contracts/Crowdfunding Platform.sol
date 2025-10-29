// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract CrowdfundingPlatform {
    struct Campaign {
        address payable creator;
        string title;
        string description;
        uint goal;
        uint deadline;
        uint amountRaised;
        bool goalReached;
    }

    mapping(uint => mapping(address => uint)) public contributions;
    Campaign[] public campaigns;

    event CampaignCreated(uint campaignId, string title, uint goal, uint deadline);
    event Funded(uint campaignId, address contributor, uint amount);
    event Withdrawn(uint campaignId, address creator, uint amount);

    // Core Function 1: Create a crowdfunding campaign
    function createCampaign(string memory _title, string memory _description, uint _goal, uint _durationInDays) public {
        require(_goal > 0, "Goal must be greater than zero");
        uint deadline = block.timestamp + (_durationInDays * 1 days);

        campaigns.push(Campaign({
            creator: payable(msg.sender),
            title: _title,
            description: _description,
            goal: _goal,
            deadline: deadline,
            amountRaised: 0,
            goalReached: false
        }));

        emit CampaignCreated(campaigns.length - 1, _title, _goal, deadline);
    }

    // Core Function 2: Fund a campaign
    function fundCampaign(uint _campaignId) public payable {
        require(_campaignId < campaigns.length, "Invalid campaign ID");
        Campaign storage campaign = campaigns[_campaignId];
        require(block.timestamp < campaign.deadline, "Campaign has ended");
        require(msg.value > 0, "Contribution must be greater than zero");

        campaign.amountRaised += msg.value;
        contributions[_campaignId][msg.sender] += msg.value;

        emit Funded(_campaignId, msg.sender, msg.value);

        if (campaign.amountRaised >= campaign.goal) {
            campaign.goalReached = true;
        }
    }

    // Core Function 3: Withdraw funds if goal is reached
    function withdrawFunds(uint _campaignId) public {
        Campaign storage campaign = campaigns[_campaignId];
        require(msg.sender == campaign.creator, "Only creator can withdraw");
        require(block.timestamp >= campaign.deadline, "Campaign not ended yet");
        require(campaign.goalReached, "Goal not reached");
        require(campaign.amountRaised > 0, "No funds to withdraw");

        uint amount = campaign.amountRaised;
        campaign.amountRaised = 0;
        campaign.creator.transfer(amount);

        emit Withdrawn(_campaignId, msg.sender, amount);
    }

    // View helper: get total number of campaigns
    function getTotalCampaigns() public view returns (uint) {
        return campaigns.length;
    }
}
