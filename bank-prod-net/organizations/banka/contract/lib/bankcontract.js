/*
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 * http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

'use strict';

const { Contract } = require('fabric-contract-api');

class BankContract extends Contract {

    constructor() {
        super('org.banknet.BankContract');
    }

    async instantiate(ctx) {
        console.log('Instantiate the BankContract');
    }

    /**
     * Issue new tokens to an account
     * @param {Context} ctx the transaction context
     * @param {String} accountId the account to issue tokens to
     * @param {String} amount the amount of tokens to issue
     */
    async issueToken(ctx, accountId, amount) {
        console.info('============= START : issueToken ===========');
        const amountInt = parseInt(amount);
        if (amountInt <= 0) {
            throw new Error('Amount must be positive');
        }

        const currentBalanceBytes = await ctx.stub.getState(accountId);
        let currentBalance = 0;
        if (currentBalanceBytes && currentBalanceBytes.length > 0) {
            currentBalance = parseInt(currentBalanceBytes.toString());
        }

        const newBalance = currentBalance + amountInt;
        await ctx.stub.putState(accountId, Buffer.from(newBalance.toString()));
        console.info(`============= END : issueToken - Account ${accountId} balance: ${newBalance} ===========`);
        return newBalance;
    }

    /**
     * Transfer tokens from one account to another
     * @param {Context} ctx the transaction context
     * @param {String} fromAccountId the account to transfer from
     * @param {String} toAccountId the account to transfer to
     * @param {String} amount the amount to transfer
     */
    async transferToken(ctx, fromAccountId, toAccountId, amount) {
        console.info('============= START : transferToken ===========');
        const amountInt = parseInt(amount);
        if (amountInt <= 0) {
            throw new Error('Amount must be positive');
        }

        const fromBalanceBytes = await ctx.stub.getState(fromAccountId);
        if (!fromBalanceBytes || fromBalanceBytes.length === 0) {
            throw new Error(`Account ${fromAccountId} does not exist`);
        }
        const fromBalance = parseInt(fromBalanceBytes.toString());

        if (fromBalance < amountInt) {
            throw new Error(`Insufficient funds in account ${fromAccountId}`);
        }

        const toBalanceBytes = await ctx.stub.getState(toAccountId);
        let toBalance = 0;
        if (toBalanceBytes && toBalanceBytes.length > 0) {
            toBalance = parseInt(toBalanceBytes.toString());
        }

        const newFromBalance = fromBalance - amountInt;
        const newToBalance = toBalance + amountInt;

        await ctx.stub.putState(fromAccountId, Buffer.from(newFromBalance.toString()));
        await ctx.stub.putState(toAccountId, Buffer.from(newToBalance.toString()));

        console.info(`============= END : transferToken - From: ${fromAccountId} (${newFromBalance}), To: ${toAccountId} (${newToBalance}) ===========`);
    }

    /**
     * Query the balance of an account
     * @param {Context} ctx the transaction context
     * @param {String} accountId the account to query
     */
    async queryBalance(ctx, accountId) {
        console.info('============= START : queryBalance ===========');
        const balanceBytes = await ctx.stub.getState(accountId);
        if (!balanceBytes || balanceBytes.length === 0) {
            throw new Error(`Account ${accountId} does not exist`);
        }
        const balance = parseInt(balanceBytes.toString());
        console.info(`============= END : queryBalance - Account ${accountId} balance: ${balance} ===========`);
        return balance;
    }

    /**
     * Query the history of an account
     * @param {Context} ctx the transaction context
     * @param {String} key the key to query history for
     */
    async queryHistory(ctx, key) {
        console.info('getting history for key: ' + key);
        let iterator = await ctx.stub.getHistoryForKey(key);
        let result = [];
        let res = await iterator.next();
        while (!res.done) {
            if (res.value) {
                console.info(`found state update with value: ${res.value.value.toString('utf8')}`);
                const obj = {
                    txId: res.value.txId,
                    timestamp: res.value.timestamp,
                    isDelete: res.value.isDelete,
                    value: res.value.value.toString('utf8')
                };
                result.push(obj);
            }
            res = await iterator.next();
        }
        await iterator.close();
        console.info(result);
        return JSON.stringify(result);
    }
}

module.exports = BankContract;
