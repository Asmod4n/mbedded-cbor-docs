// A doc comment before a #define is not in the AST of clang. docs.jq reads it from the text of the header, so a
// documented function-like macro gets an entry on the page of its @ingroup. The object-like macro and the macro with
// a plain comment have no entry: the first has no parameter list, the second has no doc comment.
#define CBOR_SMALL 7

/* Not a doc comment. */
#define CBOR_PLAIN(x) (x)

/**
 * @brief Gives the larger of @p a and `b`.
 *
 * Each argument is evaluated twice.
 * A type with no `<` does not compile.
 *
 * @code{.example}
 * message: [1]
 * call: CBOR_LARGER(1, 2)
 * result: 2
 * @endcode
 *
 * @param a the first value
 * @param b the second value
 * @return The larger value.
 * @snippet doc_reference_tools.cpp CBOR_LARGER
 * @see cbor::other
 * @see CBOR_SMALL
 *
 * @ingroup tools
 */
#define CBOR_LARGER(a, b) ((a) < (b) ? (b) : (a))

namespace cbor
{

/** @brief Gives one. */
int one();

}
