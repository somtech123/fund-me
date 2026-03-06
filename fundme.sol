// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {PriceConverter} from './price_converter.sol';

error NotOwner();

contract FundMe{
    using  PriceConverter for uint256;

    address public immutable i_owner;
    uint256 constant public MINIMUM_USD = 1 * 1e18;
    address[] public funders;
    mapping(address => uint256) public addressToAmountFund;

    constructor(){
        i_owner = msg.sender;
    }

    modifier onlyOwner(){
        if(msg.sender != i_owner){
            revert NotOwner();
        }
        _;
    }

    function fund() public payable {
        require(msg.value.getConversionRate() >= MINIMUM_USD, "didn't send enough eth");
        funders.push(msg.sender);
        addressToAmountFund[msg.sender] += msg.value;

    }

    function withdraw() public onlyOwner{
        for(uint index = 0; index < funders.length; index++){
            address funder = funders[index];
            addressToAmountFund[funder] = 0;
        }
        funders = new address[](0);

        (bool success, ) = payable(msg.sender).call{value: address(this).balance}('');
        require(success, 'call failed');
    }

    receive() external payable {
        fund();
     }

     fallback() external payable {
        fund();
      }


}