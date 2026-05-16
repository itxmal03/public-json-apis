#ifndef TRANSACTION_H
#define TRANSACTION_H

#include <string>
#include <chrono>

using namespace std;

// OOP Concept: Abstraction - Base class hiding implementation details
class Transaction
{
protected:
    string id;
    double amount;
    chrono::system_clock::time_point date;
    string description;

public:
    // Constructor
    Transaction(string id, double amount, string description);

    // Virtual destructor for proper cleanup of derived classes
    virtual ~Transaction() = default;

    // Getters (Encapsulation)
    string getId() const { return id; }
    double getAmount() const { return amount; }
    string getDescription() const { return description; }
    string getDateString() const;

    // Setters with validation (Encapsulation)
    void setAmount(double newAmount);
    void setDescription(string newDesc);

    // Pure virtual functions (Polymorphism - Abstract Class)
    virtual double calculate() const = 0;
    virtual string getType() const = 0;
    virtual string getDetails() const = 0;

    // Operator overloading (Polymorphism)
    bool operator>(const Transaction &other) const;
    bool operator<(const Transaction &other) const;
};

#endif