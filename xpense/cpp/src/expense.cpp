#include "../include/expense.h"
#include <numeric>
#include <sstream>

using namespace std;

Expense::Expense(string id, double amount, string description,
                 string groupId, string category,
                 vector<string> memberIds, string createdBy)
    : Transaction(id, amount, description),
      groupId(groupId), category(category),
      memberIds(memberIds), createdBy(createdBy) {}

void Expense::setCustomShare(string memberId, double share)
{
    customShares[memberId] = share;
}

void Expense::clearCustomShares()
{
    customShares.clear();
}

double Expense::calculate() const
{
    if (customShares.empty())
    {
        // Equal split
        if (memberIds.empty())
            return 0;
        return amount / memberIds.size();
    }
    else
    {
        // Custom split - return total (caller should use getShareForMember)
        return amount;
    }
}

double Expense::getShareForMember(string memberId) const
{
    auto it = customShares.find(memberId);
    if (it != customShares.end())
    {
        return it->second;
    }
    // If no custom share, use equal split
    if (memberIds.empty())
        return 0;
    return amount / memberIds.size();
}

bool Expense::validateCustomShares() const
{
    if (!hasCustomShares())
        return true;

    double total = 0;
    for (const auto &pair : customShares)
    {
        total += pair.second;
    }
    // Allow small floating point error
    return abs(total - amount) < 0.01;
}

string Expense::getDetails() const
{
    stringstream ss;
    ss << "Expense: " << description
       << " | Amount: Rs. " << amount
       << " | Category: " << category
       << " | Split between: " << memberIds.size() << " people";
    return ss.str();
}