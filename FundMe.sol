// SPDX-License-Identifier: MIT
pragma solidity ^0.8.34;

import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";

//1. 创建一个收款函数
//2. 记录投资人并且查看
//3. 在锁定期内，达到目标值，生产商可以提款
//4. 在锁定期内，未达目标值，投资人可以退款

contract FundMe{

    AggregatorV3Interface internal dataFeed;
    constructor() {
        //Sepolia Testnet
        dataFeed = AggregatorV3Interface(0x694AA1769357215DE4FAC081bf1f309aDC325306);
    }

    mapping (address => uint256) public fundersToAmount; // 记录投资人

    uint256 MIN_VALUE = 100 * 10 ** 18; //USD

    function fund() external payable{

        require(convertEthToUsd(msg.value) >= MIN_VALUE, "You need to spend more ETH!");
        fundersToAmount[msg.sender] = msg.value;

    }

    /**
   * Returns the latest answer.
   */
  function getChainlinkDataFeedLatestAnswer() public view returns (int256) {
    // prettier-ignore
    (
      /* uint80 roundId */
      ,
      int256 answer,
      /*uint256 startedAt*/
      ,
      /*uint256 updatedAt*/
      ,
      /*uint80 answeredInRound*/
    ) = dataFeed.latestRoundData();
    return answer;
  }

  function convertEthToUsd(uint256 ethAmount) internal returns (uint256){
        uint256 ethPrice = uint256(getChainlinkDataFeedLatestAnswer()); //precision: 10^8 $/ETH
        return ethAmount * ethPrice / (10**8);
  }
}