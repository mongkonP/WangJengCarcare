namespace WangJengCarcare.Infrastructure.Services;

public sealed class CurrentUserContext
{
    public long? UserId { get; private set; }

    public void SetUser(long userId)
    {
        if (userId <= 0)
        {
            throw new ArgumentOutOfRangeException(nameof(userId));
        }

        UserId = userId;
    }
}
