#ifndef EXPENSE_H
#define EXPENSE_H

#include "transaction.h"
#include <vector>
#include <map>

using namespace std;

// OOP Concept: Inheritance - Expense IS-A Transaction
class Expense : public Transaction
{
private:
    string groupId;
    string category;
    vector<string> memberIds;
    map<string, double> customShares; // For unequal split
    string createdBy;

public:
    // Constructor
    Expense(string id, double amount, string description,
            string groupId, string category,
            vector<string> memberIds, string createdBy);

    // For unequal split
    void setCustomShare(string memberId, double share);
    void clearCustomShares();
    bool hasCustomShares() const
    {
        return !customShares.empty();
    }

    // Calculate per-person share (Equal or Custom)
    double calculate() const override;
    double getShareForMember(string memberId) const;

    // Validate total of custom shares equals expense amount
    bool validateCustomShares() const;

    // Override virtual functions
    string getType() const override
    {
        return "Expense";
    }
    string getDetails() const override;

    // Getters
    string getGroupId() const
    {
        return groupId;
    }
    string getCategory() const
    {
        return category;
    }
    vector<string> getMemberIds() const
    {
        return memberIds;
    }
    string getCreatedBy() const
    {
        return createdBy;
    }
    int getMemberCount() const
    {
        return memberIds.size();
    }
};

#endif