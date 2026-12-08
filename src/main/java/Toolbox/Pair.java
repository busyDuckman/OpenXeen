package Toolbox;

import java.util.Objects;

/**
 * A simple immutable key/value pair.
 *
 * Replaces javafx.util.Pair, which is not bundled with JDKs after Java 8.
 */
public final class Pair<K, V>
{
    private final K key;
    private final V value;

    public Pair(K key, V value)
    {
        this.key = key;
        this.value = value;
    }

    public K getKey()
    {
        return key;
    }

    public V getValue()
    {
        return value;
    }

    @Override
    public boolean equals(Object o)
    {
        if (this == o) return true;
        if (!(o instanceof Pair)) return false;
        Pair<?, ?> other = (Pair<?, ?>) o;
        return Objects.equals(key, other.key) && Objects.equals(value, other.value);
    }

    @Override
    public int hashCode()
    {
        return Objects.hash(key, value);
    }

    @Override
    public String toString()
    {
        return key + "=" + value;
    }
}
