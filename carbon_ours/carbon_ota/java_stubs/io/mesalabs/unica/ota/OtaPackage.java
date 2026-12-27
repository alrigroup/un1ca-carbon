package io.mesalabs.unica.ota;

import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import org.json.JSONObject;

/**
 * Compile-only stub matching existing OtaPackage.smali signatures.
 * Excluded from classes.dex / smali_out so the original OtaPackage.smali
 * (with trust.der signature verification) stays authoritative.
 */
final class OtaPackage {
    private OtaPackage() {}

    static JSONObject verify(File file) throws IOException {
        throw new UnsupportedOperationException("stub");
    }

    static String prop(String key) {
        throw new UnsupportedOperationException("stub");
    }

    static byte[] read(InputStream in, int max) throws IOException {
        throw new UnsupportedOperationException("stub");
    }
}
