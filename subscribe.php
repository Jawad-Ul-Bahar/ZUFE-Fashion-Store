<?php
use PHPMailer\PHPMailer\PHPMailer;
use PHPMailer\PHPMailer\Exception;

require_once 'PHPMailer.php';
require_once 'Exception.php';
require_once 'SMTP.php';

if ($_SERVER["REQUEST_METHOD"] == "POST" && isset($_POST['subscribe_email'])) {
    $email = filter_var($_POST['subscribe_email'], FILTER_SANITIZE_EMAIL);

    if (filter_var($email, FILTER_VALIDATE_EMAIL)) {
        $mail = new PHPMailer(true);
        try {
            $mail->isSMTP();
            $mail->Host       = getenv('ZUFE_SMTP_HOST') ?: 'smtp.gmail.com';
            $mail->SMTPAuth   = true;
            $mail->Username   = getenv('ZUFE_SMTP_USER') ?: '';
            $mail->Password   = getenv('ZUFE_SMTP_PASS') ?: '';
            $mail->SMTPSecure = 'tls';
            $mail->Port       = 587;

            $mail->setFrom(getenv('ZUFE_MAIL_FROM') ?: (getenv('ZUFE_SMTP_USER') ?: 'no-reply@example.com'), 'Zufe Website');
            $mail->addAddress(getenv('ZUFE_MAIL_TO') ?: (getenv('ZUFE_SMTP_USER') ?: 'no-reply@example.com'));

            $mail->isHTML(true);
            $mail->Subject = 'New Newsletter Subscription';
            $mail->Body    = "You have a new subscriber: <strong>$email</strong>";

            $mail->send();
            echo "<script>alert('Thank you for subscribing!');</script>";
        } catch (Exception $e) {
            echo "<script>alert('Subscription failed: {$mail->ErrorInfo}');</script>";
        }
    } else {
        echo "<script>alert('Invalid email address.');</script>";
    }
}
?>
