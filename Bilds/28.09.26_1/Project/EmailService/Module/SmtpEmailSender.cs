



using MailKit.Net.Smtp;
using MimeKit;

namespace EmailService;

public class SmtpEmailSender : IEmailSender {
    private readonly EmailOptions _options;

    public SmtpEmailSender(EmailOptions options) {
        _options = options;
    }

    public async Task SendAsync(EmailMessage message) {
        var email = new MimeMessage();

        email.From.Add(
            MailboxAddress.Parse(_options.Username)
        );

        email.To.Add(
            MailboxAddress.Parse(message.To)
        );

        email.Subject = message.Subject;

        email.Body = new TextPart("plain")
        {
            Text = message.Body
        };

        using var smtp = new SmtpClient();

        await smtp.ConnectAsync(
            _options.Host,
            _options.Port,
            _options.UseSsl
        );

        await smtp.AuthenticateAsync(
            _options.Username,
            _options.Password
        );

        await smtp.SendAsync(email);

        await smtp.DisconnectAsync(true);
    }
}
