



namespace EmailService;

public interface IEmailSender {
    Task SendAsync(EmailMessage message);
}