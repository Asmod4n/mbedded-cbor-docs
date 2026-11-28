namespace cbor
{
/**
 * @brief Gives the count of the items.
 *
 * @code{.example}
 * message: [1, 2]
 * call: count(bytes)
 * result: 2
 * @endcode
 *
 * @see cbor::decode()
 * @throws std::bad_alloc when the memory runs out
 */
int count(char const *bytes);

/**
 * @ingroup decode
 */
class tree
{
};

/**
 * @brief Gives the first item.
 *
 * The proof stands in [the guide](../guides/first.md).
 *
 * @code{.example}
 * message: [1, 2]
 * call: first(bytes)
 * result: 1
 * @endcode
 */
int first(char const *bytes);
}
