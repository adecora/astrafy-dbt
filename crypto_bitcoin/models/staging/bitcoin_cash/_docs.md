{% docs bitcoin_cash_units %}
Amounts are in satoshis (100,000,000 satoshis per BCH).
{% enddocs %}

{% docs bitcoin_cash_transaction_id %}
Hash that uniquely identifies the Bitcoin Cash transaction.
{% enddocs %}

{% docs bitcoin_cash_block_id %}
Hash of the block containing the transaction.
{% enddocs %}

{% docs bitcoin_cash_block_created_at %}
UTC timestamp recorded in the header of the block containing the transaction.
{% enddocs %}

{% docs bitcoin_cash_block_month_date %}
First day of the UTC calendar month containing the block timestamp.
{% enddocs %}

{% docs bitcoin_cash_coinbase %}
True for the transaction that pays the miner the block subsidy and transaction
fees. This flag does not identify transactions involving the Coinbase exchange.
{% enddocs %}

{% docs bitcoin_cash_input_count %}
Number of previous outputs spent by the transaction. The source reports zero
for coinbase transactions.
{% enddocs %}

{% docs bitcoin_cash_output_count %}
Number of outputs created by the transaction.
{% enddocs %}

{% docs bitcoin_cash_input_amount_satoshis %}
Total value of previous outputs spent by the transaction, in satoshis.
Null for coinbase transactions because they spend no previous outputs.
{% enddocs %}

{% docs bitcoin_cash_output_amount_satoshis %}
Total value of all outputs created by the transaction, in satoshis.
{% enddocs %}

{% docs bitcoin_cash_fee_amount_satoshis %}
Transaction fee in satoshis. The source reports zero for coinbase transactions.
{% enddocs %}

{% docs bitcoin_cash_output_index %}
Zero-based position of the output in the transaction that created it.
Together with that transaction's hash, it uniquely identifies the output.
{% enddocs %}

{% docs bitcoin_cash_required_signatures %}
Number of signatures required to spend the output.
{% enddocs %}

{% docs bitcoin_cash_output_type %}
Address type associated with the output.
{% enddocs %}

{% docs bitcoin_cash_output_addresses %}
Addresses associated with the output. An output can have zero, one, or
multiple addresses.
{% enddocs %}

{% docs bitcoin_cash_output_value %}
Value of this single output in satoshis. Count it once even when the output
lists multiple addresses.
{% enddocs %}
