/* Copyright (c) 2026 Rezoss
 * SPDX-License-Identifier: GPL-3.0-or-later */
package io.mesalabs.unica.keybox;

import java.io.*;
import java.nio.charset.StandardCharsets;
import java.util.*;
import java.util.concurrent.*;

/** Detailed diagnostic metadata; opaque crypto payloads and device identifiers stay hidden. */
final class DetailedDiagnostics {
    static String sanitize(String line){
        if(!line.matches("^[VDIWEF]/TEESimulator\\s*\\(.*"))return null;
        if(line.contains("PRIVATE KEY")||line.contains("PrivateKey")||line.contains("privateKey")||line.contains("<Keybox")||line.contains("keyboxB64")||line.contains("BEGIN CERTIFICATE"))return "W · Log · Signing material omitted";
        String safe=line.replaceAll("(?i)(attestation_challenge|attestation_application_id|attestation_id_serial|attestation_id_imei|attestation_id_second_imei|serial|imei2?|meid|user_secure_id|nonce|keyBlob|key_blob|verifiedBootKey|verifiedBootHash|spki|admin.token)(=|:)[^,}\\s]+", "$1$2[redacted]");
        safe=safe.replaceAll("(?i)(key=)[0-9a-f]+", "$1[redacted]").replaceAll("\\b[0-9a-fA-F]{32,}\\b", "[redacted]");
        return safe.substring(0,Math.min(safe.length(),4096));
    }
    static List<String> read()throws Exception {
        Process p=new ProcessBuilder("/system/bin/logcat","-d","-v","brief","-s","TEESimulator:V","*:S").redirectErrorStream(true).start();
        ExecutorService executor=Executors.newSingleThreadExecutor();
        try{return executor.submit(()->{
            ArrayDeque<String> rows=new ArrayDeque<>();
            Reader reader=new InputStreamReader(p.getInputStream(),StandardCharsets.UTF_8);StringBuilder line=new StringBuilder();boolean oversized=false;int c;
            while((c=reader.read())!=-1){if(c=='\n'){if(!oversized){String safe=sanitize(line.toString());if(safe!=null){if(rows.size()==400)rows.removeFirst();rows.add(safe.charAt(0)+" · Detail · "+safe.substring(safe.indexOf(":")+1).trim());}}line.setLength(0);oversized=false;}else if(!oversized){if(line.length()<16384)line.append((char)c);else{line.setLength(0);oversized=true;}}}
            return new ArrayList<>(rows);
        }).get(8,TimeUnit.SECONDS);}finally{p.destroyForcibly();executor.shutdownNow();}
    }
}
