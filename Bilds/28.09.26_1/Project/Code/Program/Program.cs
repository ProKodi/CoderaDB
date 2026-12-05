



using EmailService;

var options = new EmailOptions
{
    Host = "smtp.gmail.com",
    Port = 587,

    Username = "моя почта",
    Password = "код по ссылке гпт в акке ",

    UseSsl = false
};

IEmailSender emailSender = new SmtpEmailSender(options);

var message = new EmailMessage
{
    To = "denisbuhanov8@gmail.com",
    Subject = "Тестовое письмо",
    Body = "Привет! Это письмо отправлено из C#."
};

await emailSender.SendAsync(message);

Console.WriteLine("Письмо отправлено!");