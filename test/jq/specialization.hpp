// A specialization of a template of std stands outside the namespace cbor, so the AST that docs.jq reads does not
// hold its comment. docs.jq reads the comment and the head of the specialization from the text of the header. The
// second specialization proves that the name ends before the base class and that a body on the next line is not a
// part of the signature.
#include <format>
#include <string>
#include <system_error>

namespace cbor
{

/** @brief The errors. */
enum class error { none, bad };

}

/**
 * @brief Marks cbor::error as an error code enum.
 *
 * So a `cbor::error` converts to a `std::error_code`.
 *
 * @code{.example}
 * message: {}
 * call: std::is_error_code_enum_v<cbor::error>
 * result: true
 * @endcode
 *
 * @see cbor::error
 *
 * @ingroup errors
 */
template <>
struct std::is_error_code_enum<cbor::error> : std::true_type {};

/**
 * @brief Formats a cbor::error as its number.
 *
 * @ingroup errors
 */
template <>
struct std::formatter<cbor::error> : std::formatter<std::string>
{
    template <class FormatContext>
    auto format(cbor::error const e, FormatContext &ctx) const
    {
        return std::formatter<std::string>::format(std::to_string(static_cast<int>(e)), ctx);
    }
};
