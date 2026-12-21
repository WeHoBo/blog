package com.blog.front.english;

import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.junit.jupiter.api.Test;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.web.server.ResponseStatusException;

import java.io.ByteArrayOutputStream;
import java.nio.charset.StandardCharsets;
import java.util.List;
import java.util.Set;

import static org.junit.jupiter.api.Assertions.*;

class EnglishImportTest {
    private MockMultipartFile csv(String rows) {
        return new MockMultipartFile("file", "words.csv", "text/csv", rows.getBytes(StandardCharsets.UTF_8));
    }

    @Test void csvKeepsQuotedCommasAndMapsShortSearchTerms() {
        var rows = EnglishImport.parse(csv("\uFEFF单词,音标,词性,译文,例句,例句翻译\r\n"
                + " go ,/ɡəʊ/,v.,前往,\"Go now, Tom.\",出发吧。"));
        assertEquals(1, rows.size());
        assertEquals("Go now, Tom.", rows.get(0).example());
        Set<String> index = EnglishTerms.index(rows.get(0));
        for (var q : List.of("GO", "Go tom", "前", "前往", "出发吧")) {
            assertTrue(index.containsAll(EnglishTerms.search(q)), q);
        }
        assertFalse(index.containsAll(EnglishTerms.search("出往")));
        assertThrows(ResponseStatusException.class, () -> EnglishTerms.search("%%%"));
    }

    @Test void xlsxAndCsvShareValidation() throws Exception {
        try (var book = new XSSFWorkbook(); var bytes = new ByteArrayOutputStream()) {
            var row = book.createSheet().createRow(0);
            var cells = List.of("don't", "/dəʊnt/", "v.", "不要", "Don't go.");
            for (int i=0; i<cells.size(); i++) row.createCell(i).setCellValue(cells.get(i));
            book.write(bytes);
            var excel = new MockMultipartFile("file", "words.xlsx", "application/octet-stream", bytes.toByteArray());
            assertEquals(EnglishImport.parse(csv(String.join(",", cells))), EnglishImport.parse(excel));
        }
        var err = assertThrows(ResponseStatusException.class, () -> EnglishImport.parse(csv(
                "单词,音标,词性,译文,例句\nvalid,/x/,adj.,有效的,A valid reply.\ntree,,n.,树,A tree.")));
        assertTrue(err.getReason().contains("3") && err.getReason().contains("音标"), err.getReason());
    }
}
