// docs.jq reads the comment of a macro from the text, with the commands that it knows. A command that it does not
// know must stop the build, so that no part of a comment is lost without a word.
/**
 * @brief Gives its argument.
 *
 * @warning The argument is evaluated once.
 *
 * @ingroup tools
 */
#define CBOR_SAME(x) (x)

namespace cbor
{

/** @brief Gives one. */
int one();

}
