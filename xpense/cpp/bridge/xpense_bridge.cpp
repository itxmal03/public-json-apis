#include <string>
#include <vector>
#include <sstream>
#include <map>
#include <cstring>
#include <cmath>
#include "../include/expense.h"
#include "../include/payment.h"
#include "../include/balance_calculator.h"

using namespace std;

// Helper to convert string to char*
char *toCString(const string &str)
{
    char *result = new char[str.length() + 1];
    strcpy(result, str.c_str());
    return result;
}

extern "C"
{

    // ========== Basic Calculation Functions ==========

    double calculate_equal_share(double total, int memberCount)
    {
        if (memberCount <= 0)
            return 0;
        return total / memberCount;
    }

    bool validate_split_total(double total, double *shares, int count)
    {
        double sum = 0;
        for (int i = 0; i < count; i++)
        {
            sum += shares[i];
        }
        return fabs(sum - total) < 0.01;
    }

    double calculate_net_balance(double *expenses, int expCount,
                                 double *payments, int payCount)
    {
        double totalExpenses = 0, totalPayments = 0;
        for (int i = 0; i < expCount; i++)
            totalExpenses += expenses[i];
        for (int i = 0; i < payCount; i++)
            totalPayments += payments[i];
        return totalPayments - totalExpenses;
    }

    // ========== Balance Engine Functions ==========

    void *create_balance_engine()
    {
        return new BalanceEngine();
    }

    void destroy_balance_engine(void *engine)
    {
        delete static_cast<BalanceEngine *>(engine);
    }

    double get_balance_from_engine(void *engine, const char *userId)
    {
        BalanceEngine *be = static_cast<BalanceEngine *>(engine);
        return be->getBalance(string(userId));
    }

    void reset_balance_engine(void *engine)
    {
        BalanceEngine *be = static_cast<BalanceEngine *>(engine);
        be->reset();
    }

    bool validate_balance_engine(void *engine)
    {
        BalanceEngine *be = static_cast<BalanceEngine *>(engine);
        return be->validateTotal();
    }

    // ========== Utility Functions ==========

    void free_string(char *str)
    {
        delete[] str;
    }
}