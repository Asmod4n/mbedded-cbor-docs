#define CBOR_DELETE(reason) delete

namespace cbor
{

struct box {
    /**
     * @brief Takes a long.
     *
     * The value is kept.
     */
    void take(long value);

    /** @brief Does not compile: take() takes a long. */
    void take(int) = CBOR_DELETE("take takes a long");

    /** @brief Tells whether two boxes are the same box. */
    friend bool operator==(box, box) = default;
};

}
