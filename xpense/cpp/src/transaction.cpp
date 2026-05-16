#include "../include/transaction.h"
#include <chrono>
#include <iomanip>
#include <sstream>

using namespace std;
using namespace chrono;

Transaction::Transaction(string id, double amount, string description)
    : id(id), amount(amount), description(description) {
    date = system_clock::now();
}

string Transaction::getDateString() const {
    auto time_t = system_clock::to_time_t(date);
    stringstream ss;
    ss << put_time(localtime(&time_t), "%Y-%m-%d %H:%M");
    return ss.str();
}

void Transaction::setAmount(double newAmount) {
    if (newAmount >= 0) {
        amount = newAmount;
    }
}

void Transaction::setDescription(string newDesc) {
    description = newDesc;
}

bool Transaction::operator>(const Transaction& other) const {
    return amount > other.amount;
}

bool Transaction::operator<(const Transaction& other) const {
    return amount < other.amount;
}