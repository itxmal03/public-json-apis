#ifndef BALANCE_CALCULATOR_H
#define BALANCE_CALCULATOR_H

#include <map>
#include <vector>
#include <string>
#include <tuple>
#include "expense.h"
#include "payment.h"

using namespace std;

// OOP Concept: Template Class (Generic Programming)
template<typename T>
class BalanceCalculator {
private:
    map<string, T> balances;
    vector<tuple<string, string, T>> simplifiedDebts;
    
public:
    void addExpense(const Expense& expense);
    void addPayment(const Payment& payment);
    T getBalance(const string& userId) const;
    map<string, T> getAllBalances() const { return balances; }
    void simplifyDebts();
    vector<tuple<string, string, T>> getSimplifiedDebts() const { return simplifiedDebts; }
    bool isSettled() const;
    void clear();
};

// Specialized class for double balances
class BalanceEngine {
private:
    map<string, double> balances;
    
public:
    void addExpense(const Expense& expense);
    void addPayment(const Payment& payment);
    double getBalance(const string& userId) const;
    map<string, double> getNetBalances() const;
    vector<tuple<string, string, double>> getSimplifiedTransactions() const;
    bool validateTotal() const;
    void reset();
};

#endif