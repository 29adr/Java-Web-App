package helper;

import java.util.Properties;
import javax.mail.*;
import javax.mail.internet.*;

public class EmailSenderHelper {

    public static boolean trimiteEmail(String toEmail, String subject, String bodyContent) {
        final String fromEmail = ""; 
        final String password = "";  

        Properties props = new Properties();
        props.put("mail.smtp.host", "smtp.gmail.com"); 
        props.put("mail.smtp.port", "587"); 
        props.put("mail.smtp.auth", "true"); 
        props.put("mail.smtp.starttls.enable", "true");

        Session session = Session.getInstance(props, new Authenticator() {
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(fromEmail, password);
            }
        });

        try {
            Message message = new MimeMessage(session);
            message.setFrom(new InternetAddress(fromEmail));
            message.setRecipient(Message.RecipientType.TO, new InternetAddress(toEmail));
            message.setSubject(subject);

            String htmlContent = """
                <html>
                    <body style="font-family: Arial, sans-serif; background-color: #f4f4f4; padding: 20px;">
                        <div style="max-width: 600px; margin: auto; background-color: white; border-radius: 10px; overflow: hidden; box-shadow: 0 0 10px rgba(0,0,0,0.1);">
                            <div style="background-color: #0A66C2; padding: 20px; color: white; text-align: center;">
                                <h2 style="margin: 10px 0;">Salutari din partea echipei noastre!</h2>
                            </div>
                            <div style="padding: 20px; color: #333;">
                                %s
                            </div>
                            <div style="background-color: #f1f1f1; padding: 15px; text-align: center; font-size: 12px; color: #777;">
                                  2025 Multiman. Toate drepturile rezervate. <br>
                                <a style="color: #0A66C2;">multiman.ro</a>
                            </div>
                        </div>
                    </body>
                </html>
                """.formatted(bodyContent);

            message.setContent(htmlContent, "text/html; charset=utf-8");

            Transport.send(message);
            System.out.println("Email trimis cu succes catre: " + toEmail);
            return true;
        } catch (MessagingException e) {
            e.printStackTrace();
            System.out.println("Eroare la trimiterea emailului catre: " + toEmail);
            return false;
        }
    }
}
