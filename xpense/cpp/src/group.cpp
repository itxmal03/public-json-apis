#include "../include/group.h"
#include <algorithm>
#include <chrono>
#include <iomanip>
#include <sstream>

using namespace std;
using namespace chrono;

Group::Group(string id, string name, string category, string ownerId)
    : id(id), name(name), category(category), ownerId(ownerId)
{
    createdAt = system_clock::now();
    adminIds.push_back(ownerId);
    memberIds.push_back(ownerId);
}

bool Group::addMember(string userId, bool isAdmin)
{
    if (isMember(userId))
        return false;

    memberIds.push_back(userId);
    if (isAdmin)
    {
        adminIds.push_back(userId);
    }
    balances[userId] = 0;
    return true;
}

bool Group::removeMember(string userId)
{
    if (userId == ownerId)
        return false; // Can't remove owner

    auto it = find(memberIds.begin(), memberIds.end(), userId);
    if (it != memberIds.end())
    {
        memberIds.erase(it);

        // Remove from admins if present
        auto adminIt = find(adminIds.begin(), adminIds.end(), userId);
        if (adminIt != adminIds.end())
        {
            adminIds.erase(adminIt);
        }

        balances.erase(userId);
        return true;
    }
    return false;
}

bool Group::promoteToAdmin(string userId)
{
    if (!isMember(userId))
        return false;
    if (isAdmin(userId))
        return false;

    adminIds.push_back(userId);
    return true;
}

bool Group::demoteFromAdmin(string userId)
{
    if (userId == ownerId)
        return false; // Can't demote owner
    if (!isAdmin(userId))
        return false;

    auto it = find(adminIds.begin(), adminIds.end(), userId);
    if (it != adminIds.end())
    {
        adminIds.erase(it);
        return true;
    }
    return false;
}

bool Group::isMember(string userId) const
{
    return find(memberIds.begin(), memberIds.end(), userId) != memberIds.end();
}

bool Group::isAdmin(string userId) const
{
    return find(adminIds.begin(), adminIds.end(), userId) != adminIds.end();
}

bool Group::isOwner(string userId) const
{
    return userId == ownerId;
}

void Group::updateBalance(string userId, double amount)
{
    balances[userId] += amount;
}

double Group::getBalance(string userId) const
{
    auto it = balances.find(userId);
    if (it != balances.end())
    {
        return it->second;
    }
    return 0;
}

double Group::getTotalBalance() const
{
    double total = 0;
    for (const auto &pair : balances)
    {
        total += pair.second;
    }
    return total;
}

string Group::getCreatedAtString() const
{
    auto time_t = system_clock::to_time_t(createdAt);
    stringstream ss;
    ss << put_time(localtime(&time_t), "%Y-%m-%d");
    return ss.str();
}