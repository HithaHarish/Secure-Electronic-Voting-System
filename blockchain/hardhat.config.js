require("@nomicfoundation/hardhat-toolbox");
require("dotenv").config();

module.exports = {
  solidity: "0.8.18",
  networks: {
    ganache: {
      url: "http://127.0.0.1:7545",   // GANACHE RPC URL
      accounts: [process.env.PRIVATE_KEY] // Put your Ganache private key here
    }
  }
};
