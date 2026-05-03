package com.controller;

import com.utils.DBConnection;
import com.itextpdf.text.*;
import com.itextpdf.text.pdf.*;

import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/GenerateReportCardPDF")
public class GenerateReportCardPDF extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        Integer studentId = (Integer) session.getAttribute("studentId");
        String studentName = (String) session.getAttribute("studentName");

        if (studentId == null) {
            response.sendRedirect("studentLogin.jsp");
            return;
        }

        String examIdStr = request.getParameter("exam");
        if (examIdStr == null || examIdStr.isEmpty()) {
            response.sendRedirect("studentMarks.jsp");
            return;
        }

        int examId = Integer.parseInt(examIdStr);

        response.setContentType("application/pdf");
        response.setHeader("Content-Disposition", "attachment; filename=ReportCard_" + studentName + ".pdf");

        Document document = new Document(PageSize.A4);
        try {
            PdfWriter.getInstance(document, response.getOutputStream());
            document.open();

            // Fonts
            Font titleFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 18, BaseColor.BLUE);
            Font headFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 12, BaseColor.WHITE);
            Font cellFont = FontFactory.getFont(FontFactory.HELVETICA, 12, BaseColor.BLACK);

            // Add Title
            Paragraph title = new Paragraph("Report Card", titleFont);
            title.setAlignment(Element.ALIGN_CENTER);
            document.add(title);

            // Fetch Exam Name
            String examName = "";
            try (Connection con = DBConnection.getConnection()) {
                PreparedStatement psExam = con.prepareStatement("SELECT exam_name FROM exam_schedule WHERE id=?");
                psExam.setInt(1, examId);
                ResultSet rsExam = psExam.executeQuery();
                if (rsExam.next()) {
                    examName = rsExam.getString("exam_name");
                }
            }

            document.add(new Paragraph("Exam: " + examName, FontFactory.getFont(FontFactory.HELVETICA_BOLD, 14)));
            document.add(new Paragraph("Student: " + studentName, FontFactory.getFont(FontFactory.HELVETICA_BOLD, 14)));
            document.add(Chunk.NEWLINE);

            // Table for Marks
            PdfPTable table = new PdfPTable(3); // 3 columns
            table.setWidthPercentage(100);
            table.setWidths(new int[]{5, 2, 2});

            // Table Header
            PdfPCell h1 = new PdfPCell(new Phrase("Subject", headFont));
            h1.setBackgroundColor(BaseColor.BLUE);
            h1.setHorizontalAlignment(Element.ALIGN_CENTER);
            h1.setPadding(5);
            table.addCell(h1);

            PdfPCell h2 = new PdfPCell(new Phrase("Marks Obtained", headFont));
            h2.setBackgroundColor(BaseColor.BLUE);
            h2.setHorizontalAlignment(Element.ALIGN_CENTER);
            h2.setPadding(5);
            table.addCell(h2);

            PdfPCell h3 = new PdfPCell(new Phrase("Total Marks", headFont));
            h3.setBackgroundColor(BaseColor.BLUE);
            h3.setHorizontalAlignment(Element.ALIGN_CENTER);
            h3.setPadding(5);
            table.addCell(h3);

            int totalMarks = 0, totalOutOf = 0, subjectCount = 0;

            // Fetch marks
            try (Connection con = DBConnection.getConnection()) {
                PreparedStatement psMarks = con.prepareStatement(
                        "SELECT s.name AS subject_name, m.marks, m.totalmarks " +
                        "FROM marks m " +
                        "JOIN subject s ON m.subject_id = s.id " +
                        "WHERE m.student_id=? AND m.exam_id=?"
                );
                psMarks.setInt(1, studentId);
                psMarks.setInt(2, examId);
                ResultSet rs = psMarks.executeQuery();
                boolean hasData = false;

                while (rs.next()) {
                    hasData = true;
                    subjectCount++;
                    int marks = rs.getInt("marks");
                    int total = rs.getInt("totalmarks");
                    totalMarks += marks;
                    totalOutOf += total;

                    PdfPCell cell1 = new PdfPCell(new Phrase(rs.getString("subject_name"), cellFont));
                    cell1.setHorizontalAlignment(Element.ALIGN_CENTER);
                    cell1.setPadding(5);
                    table.addCell(cell1);

                    PdfPCell cell2 = new PdfPCell(new Phrase(String.valueOf(marks), cellFont));
                    cell2.setHorizontalAlignment(Element.ALIGN_CENTER);
                    cell2.setPadding(5);
                    table.addCell(cell2);

                    PdfPCell cell3 = new PdfPCell(new Phrase(String.valueOf(total), cellFont));
                    cell3.setHorizontalAlignment(Element.ALIGN_CENTER);
                    cell3.setPadding(5);
                    table.addCell(cell3);
                }

                if (!hasData) {
                    PdfPCell noData = new PdfPCell(new Phrase("No marks available", cellFont));
                    noData.setColspan(3);
                    noData.setHorizontalAlignment(Element.ALIGN_CENTER);
                    noData.setPadding(10);
                    table.addCell(noData);
                }
            }

            document.add(table);
            document.add(Chunk.NEWLINE);

            // Add Total, Percentage & Grade
            if (subjectCount > 0) {
                int percentage = (int) ((totalMarks * 100.0) / totalOutOf);
                String grade = (percentage >= 90) ? "A+" :
                               (percentage >= 80) ? "A" :
                               (percentage >= 70) ? "B" :
                               (percentage >= 60) ? "C" : "D";

                Paragraph totalPara = new Paragraph("Total Marks: " + totalMarks + " / " + totalOutOf, cellFont);
                totalPara.setAlignment(Element.ALIGN_LEFT);
                document.add(totalPara);

                Paragraph percentPara = new Paragraph("Percentage: " + percentage + " %", cellFont);
                percentPara.setAlignment(Element.ALIGN_LEFT);
                document.add(percentPara);

                Paragraph gradePara = new Paragraph("Grade: " + grade, cellFont);
                gradePara.setAlignment(Element.ALIGN_LEFT);
                document.add(gradePara);
            }

            document.close();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
