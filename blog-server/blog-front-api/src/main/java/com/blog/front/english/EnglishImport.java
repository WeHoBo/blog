package com.blog.front.english;

import cn.hutool.core.text.csv.CsvUtil;
import org.apache.poi.ss.usermodel.DataFormatter;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.server.ResponseStatusException;

import java.io.InputStream;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;

import static com.blog.front.english.EnglishModel.Definition;
import static com.blog.front.english.EnglishModel.ImportRow;
import static com.blog.front.english.EnglishTerms.invalid;

/** 第一行允许模板表头。空行略过，有错误的行在写入前整批报告。第 7 列「家族」可选。 */
final class EnglishImport {
    private EnglishImport() {}

    static List<ImportRow> parse(MultipartFile file) {
        if (file.isEmpty() || file.getSize() > 5 * 1024 * 1024) throw invalid("请选择不超过 5 MB 的词库文件");
        String name = String.valueOf(file.getOriginalFilename()).toLowerCase(Locale.ROOT);
        var rows = new ArrayList<ImportRow>();
        try (InputStream input = file.getInputStream()) {
            if (name.endsWith(".csv")) {
                try (var reader = CsvUtil.getReader(new InputStreamReader(input, StandardCharsets.UTF_8))) {
                    for (var row : reader) add(rows, row.getRawList(), row.getOriginalLineNumber() + 1);
                }
            } else if (name.endsWith(".xlsx")) {
                try (var book = new XSSFWorkbook(input)) {
                    var format = new DataFormatter(Locale.ROOT);
                    for (Row row : book.getSheetAt(0)) {
                        List<String> cells = new ArrayList<>();
                        for (int i = 0; i < 7; i++) cells.add(format.formatCellValue(row.getCell(i)));
                        add(rows, cells, row.getRowNum() + 1L);
                    }
                }
            } else throw invalid("支持 UTF-8 CSV 或 Excel 工作簿（.xlsx）");
        } catch (ResponseStatusException e) {
            throw e;
        } catch (Exception e) {
            throw invalid("无法读取词库，请检查文件类型和编码");
        }
        if (rows.isEmpty()) throw invalid("未读到任何单词，请按模板填写");
        return rows;
    }

    private static void add(List<ImportRow> rows, List<String> cells, long line) {
        if (cells.stream().allMatch(String::isBlank)) return;
        String first = cells.get(0).replace("\uFEFF", "").strip();
        if (rows.isEmpty() && (first.equals("单词") || ((first.equalsIgnoreCase("word") || first.equalsIgnoreCase("spelling"))
                && cells.size() > 1 && cells.get(1).equalsIgnoreCase("phonetic")))) return;
        if (rows.size() >= 10000) throw invalid("每次最多导入 10000 行");
        if (cells.size() < 5) throw invalid("第 " + line + " 行缺少字段，请使用模板列顺序");
        try {
            Definition word = EnglishTerms.validate(new Definition(first, cells.get(1), cells.get(2), cells.get(3),
                    cells.get(4), cells.size() > 5 ? cells.get(5) : ""));
            String family = cells.size() > 6 ? EnglishTerms.family(cells.get(6)) : null;
            rows.add(new ImportRow(word, family));
        } catch (ResponseStatusException e) {
            throw invalid("第 " + line + " 行，" + e.getReason());
        }
    }
}
