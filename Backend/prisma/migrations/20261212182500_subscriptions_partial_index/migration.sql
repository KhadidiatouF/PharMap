-- DropIndex
DROP INDEX "subscriptions_one_current_per_pharmacy";

-- CreateIndex
CREATE UNIQUE INDEX "subscriptions_one_current_per_pharmacy" ON "subscriptions"("pharmacy_id") WHERE (status = 'trial' OR status = 'active');

