// kitforge-jks-sde.java -- run as `java kitforge-jks-sde.java <keystore> <SOURCE_DATE_EPOCH> <storepass>` (JDK 11+
// source launcher; no compile step, nothing left behind).
//
// ca-certificates-java builds /etc/ssl/certs/java/cacerts (JKS) with Java's KeyStore API, which stamps every entry
// with the time it was added. That timestamp was the ONLY difference between the published opensearch 3.9.0 image
// and its bit-for-bit rebuild in the layer that installs the debs (chain 542, 2026-10-12: same 121 certificates, same
// order, different dates). This rewrites each entry's date to SOURCE_DATE_EPOCH and recomputes the store's SHA-1
// integrity digest (JKS: SHA-1 over the password as UTF-16BE, the bytes "Mighty Aphrodite", then the store body).
// Only trusted-certificate entries (tag 2) are expected; anything else stops the build.
import java.io.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.security.MessageDigest;

public class KitforgeJksSde {
    public static void main(String[] a) throws Exception {
        if (a.length != 3) throw new IllegalArgumentException("usage: <keystore> <SOURCE_DATE_EPOCH> <storepass>");
        Path p = Paths.get(a[0]);
        long millis = Long.parseLong(a[1]) * 1000L;
        byte[] in = Files.readAllBytes(p);
        DataInputStream r = new DataInputStream(new ByteArrayInputStream(in, 0, in.length - 20));
        ByteArrayOutputStream body = new ByteArrayOutputStream();
        DataOutputStream w = new DataOutputStream(body);
        int magic = r.readInt(), version = r.readInt(), count = r.readInt();
        if (magic != 0xFEEDFEED || version != 2) throw new IOException(p + ": not a version-2 JKS keystore");
        w.writeInt(magic); w.writeInt(version); w.writeInt(count);
        for (int i = 0; i < count; i++) {
            int tag = r.readInt();
            if (tag != 2) throw new IOException(p + ": entry " + i + " is not a trusted certificate (tag " + tag + ")");
            w.writeInt(tag);
            w.writeUTF(r.readUTF());          // alias
            r.readLong(); w.writeLong(millis); // creation date
            w.writeUTF(r.readUTF());          // certificate type
            byte[] cert = new byte[r.readInt()];
            r.readFully(cert);
            w.writeInt(cert.length); w.write(cert);
        }
        if (r.available() != 0) throw new IOException(p + ": " + r.available() + " unexpected bytes before the digest");
        w.flush();
        MessageDigest md = MessageDigest.getInstance("SHA-1");
        for (char c : a[2].toCharArray()) { md.update((byte) (c >> 8)); md.update((byte) c); }
        md.update("Mighty Aphrodite".getBytes(StandardCharsets.UTF_8));
        // the store's own digest must check out before it is rewritten
        md.update(in, 0, in.length - 20);
        byte[] old = md.digest();
        for (int i = 0; i < 20; i++)
            if (old[i] != in[in.length - 20 + i]) throw new IOException(p + ": integrity digest does not match the password");
        for (char c : a[2].toCharArray()) { md.update((byte) (c >> 8)); md.update((byte) c); }
        md.update("Mighty Aphrodite".getBytes(StandardCharsets.UTF_8));
        md.update(body.toByteArray());
        w.write(md.digest());
        w.flush();
        Files.write(p, body.toByteArray());
        System.out.println("kitforge-jks-sde: " + p + ": " + count + " entries dated " + a[1]);
    }
}
