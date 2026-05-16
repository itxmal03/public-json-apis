#include "../include/balance_calculator.h"
#include <algorithm>
#include <cmath>
#include <queue>
#include <tuple>
#include <functional>

using namespace std;

// Template class implementation
template<typename T>
void BalanceCalculator<T>::addExpense(const Expense& expense) {
    vector<string> members = expense.getMemberIds();
    double perPerson = expense.calculate();
    
    if (!expense.hasCustomShares()) {
        // Equal split
        for (const string& member : members) {
            balances[member] -= static_cast<T>(perPerson);
        }
    } else {
        // Custom split
        for (const string& member : members) {
            double share = expense.getShareForMember(member);
            balances[member] -= static_cast<T>(share);
        }
    }
}

template<typename T>
void BalanceCalculator<T>::addPayment(const Payment& payment) {
    string fromUser = payment.getFromUserId();
    string toUser = payment.getToUserId();
    double amount = payment.calculate();
    
    balances[fromUser] -= static_cast<T>(amount);
    balances[toUser] += static_cast<T>(amount);
}

template<typename T>
T BalanceCalculator<T>::getBalance(const string& userId) const {
    auto it = balances.find(userId);
    if (it != balances.end()) {
        return it->second;
    }
    return 0;
}

template<typename T>
void BalanceCalculator<T>::simplifyDebts() {
    vector<pair<string, T>> creditors;
    vector<pair<string, T>> debtors;
    
    for (const auto& pair : balances) {
        if (pair.second > 0) {
            creditors.push_back(pair);
        } else if (pair.second < 0) {
            debtors.push_back({pair.first, -pair.second});
        }
    }
    
    simplifiedDebts.clear();
    
    size_t i = 0, j = 0;
    while (i < debtors.size() && j < creditors.size()) {
        T minAmount = min(debtors[i].second, creditors[j].second);
        
        // FIXED: Use tuple for 3 values
        simplifiedDebts.push_back(make_tuple(debtors[i].first, creditors[j].first, minAmount));
        
        debtors[i].second -= minAmount;
        creditors[j].second -= minAmount;
        
        if (abs(debtors[i].second) < 0.01) i++;
        if (abs(creditors[j].second) < 0.01) j++;
    }
}

template<typename T>
bool BalanceCalculator<T>::isSettled() const {
    for (const auto& pair : balances) {
        if (abs(pair.second) > 0.01) {
            return false;
        }
    }
    return true;
}

template<typename T>
void BalanceCalculator<T>::clear() {
    balances.clear();
    simplifiedDebts.clear();
}

// Explicit template instantiation
template class BalanceCalculator<double>;

// ============================================
// BalanceEngine Implementation
// ============================================

void BalanceEngine::addExpense(const Expense& expense) {
    vector<string> members = expense.getMemberIds();
    int count = static_cast<int>(members.size());
    
    if (!expense.hasCustomShares()) {
        double perPerson = expense.getAmount() / count;
        for (const string& member : members) {
            balances[member] -= perPerson;
        }
    } else {
        for (const string& member : members) {
            double share = expense.getShareForMember(member);
            balances[member] -= share;
        }
    }
}

void BalanceEngine::addPayment(const Payment& payment) {
    balances[payment.getFromUserId()] -= payment.getAmount();
    balances[payment.getToUserId()] += payment.getAmount();
}

double BalanceEngine::getBalance(const string& userId) const {
    auto it = balances.find(userId);
    if (it != balances.end()) {
        return it->second;
    }
    return 0;
}

map<string, double> BalanceEngine::getNetBalances() const {
    return balances;
}

vector<tuple<string, string, double>> BalanceEngine::getSimplifiedTransactions() const {
    vector<pair<string, double>> creditors;
    vector<pair<string, double>> debtors;
    
    for (const auto& pair : balances) {
        if (pair.second > 0.01) {
            creditors.push_back(pair);
        } else if (pair.second < -0.01) {
            debtors.push_back({pair.first, -pair.second});
        }
    }
    
    vector<tuple<string, string, double>> result;
    
    size_t i = 0, j = 0;
    while (i < debtors.size() && j < creditors.size()) {
        double amount = min(debtors[i].second, creditors[j].second);
        result.push_back(make_tuple(debtors[i].first, creditors[j].first, amount));
        
        debtors[i].second -= amount;
        creditors[j].second -= amount;
        
        if (debtors[i].second < 0.01) i++;
        if (creditors[j].second < 0.01) j++;
    }
    
    return result;
}

bool BalanceEngine::validateTotal() const {
    double total = 0;
    for (const auto& pair : balances) {
        total += pair.second;
    }
    return abs(total) < 0.01;
}

void BalanceEngine::reset() {
    balances.clear();
}